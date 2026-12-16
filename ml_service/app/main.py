from __future__ import annotations

import io
import os
from contextlib import asynccontextmanager
from typing import Any

import cv2
import numpy as np
import torch
from fastapi import FastAPI, File, HTTPException, UploadFile
from PIL import Image, UnidentifiedImageError
from transformers import AutoImageProcessor, AutoModelForImageClassification

MODEL_ID = os.getenv("ML_MODEL_ID", "dima806/garbage_types_image_detection")
MODEL_VERSION = os.getenv("ML_MODEL_VERSION", "dima806/garbage_types_image_detection")
BLUR_THRESHOLD = float(os.getenv("ML_BLUR_THRESHOLD", "80"))
MAX_IMAGE_BYTES = 5 * 1024 * 1024

LABEL_CATEGORY = {
    "battery": "elektronik",
    "biological": "organik",
    "brown_glass": "kaca",
    "green_glass": "kaca",
    "white_glass": "kaca",
    "cardboard": "kertas",
    "paper": "kertas",
    "metal": "logam",
    "plastic": "plastik",
    "clothes": "lainnya",
    "shoes": "lainnya",
    "trash": "lainnya",
}
processor: Any | None = None
model: Any | None = None
model_error: str | None = None


def normalize_label(label: str) -> str:
    return label.strip().lower().replace("-", "_").replace(" ", "_")


def map_category(label: str) -> str:
    normalized = normalize_label(label)
    if normalized not in LABEL_CATEGORY:
        raise ValueError(f"Model returned an unmapped label: {label}")
    return LABEL_CATEGORY[normalized]


def image_quality(image: Image.Image) -> tuple[float, bool, str | None]:
    if image.width < 640 or image.height < 640:
        return 0.0, True, "low_resolution"

    rgb = np.asarray(image.convert("RGB"))
    gray = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    blur_score = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    is_blurry = blur_score < BLUR_THRESHOLD
    return blur_score, is_blurry, "blurry" if is_blurry else None


def perceptual_hash(image: Image.Image) -> str:
    gray = cv2.cvtColor(np.asarray(image.convert("RGB")), cv2.COLOR_RGB2GRAY)
    resized = cv2.resize(gray, (32, 32), interpolation=cv2.INTER_AREA).astype(np.float32)
    frequencies = cv2.dct(resized)[:8, :8]
    median = float(np.median(frequencies[1:, :]))
    bits = (frequencies >= median).flatten()
    value = 0
    for bit in bits:
        value = (value << 1) | int(bit)
    return f"{value:016x}"

def predict_image(image: Image.Image, loaded_processor: Any, loaded_model: Any) -> dict[str, Any]:
    blur_score, is_blurry, quality_reason = image_quality(image)
    if is_blurry:
        return {
            "prediction_label": "unknown",
            "predicted_category": "lainnya",
            "confidence": 0.0,
            "blur_score": blur_score,
            "perceptual_hash": perceptual_hash(image),
            "is_blurry": True,
            "quality_reason": quality_reason,
            "model_version": MODEL_VERSION,
        }

    inputs = loaded_processor(images=image.convert("RGB"), return_tensors="pt")
    with torch.inference_mode():
        logits = loaded_model(**inputs).logits
        probabilities = torch.softmax(logits, dim=-1)[0]

    index = int(torch.argmax(probabilities).item())
    label = loaded_model.config.id2label[index]
    return {
        "prediction_label": normalize_label(label),
        "predicted_category": map_category(label),
        "confidence": float(probabilities[index].item()),
        "blur_score": blur_score,
        "perceptual_hash": perceptual_hash(image),
        "is_blurry": False,
        "quality_reason": None,
        "model_version": MODEL_VERSION,
    }


@asynccontextmanager
async def lifespan(_: FastAPI):
    global processor, model, model_error
    try:
        processor = AutoImageProcessor.from_pretrained(MODEL_ID)
        model = AutoModelForImageClassification.from_pretrained(MODEL_ID)
        model.eval()
        for label in model.config.id2label.values():
            map_category(label)
        model_error = None
    except Exception as error:  # model download/configuration failure is surfaced by health and predict.
        processor = None
        model = None
        model_error = type(error).__name__
    yield


app = FastAPI(title="Go Green Waste Classifier", version="1.0.0", lifespan=lifespan)


@app.get("/health")
def health() -> dict[str, Any]:
    return {"status": "ok" if model is not None else "unavailable", "model_loaded": model is not None, "model_version": MODEL_VERSION, "error": model_error}


@app.post("/predict")
async def predict(file: UploadFile = File(...)) -> dict[str, Any]:
    if model is None or processor is None:
        raise HTTPException(status_code=503, detail="Classification model is unavailable")
    if file.content_type not in {"image/jpeg", "image/png", "image/webp"}:
        raise HTTPException(status_code=415, detail="Unsupported image type")

    contents = await file.read(MAX_IMAGE_BYTES + 1)
    if len(contents) > MAX_IMAGE_BYTES:
        raise HTTPException(status_code=413, detail="Image exceeds 5 MB")
    try:
        image = Image.open(io.BytesIO(contents))
        image.load()
    except (UnidentifiedImageError, OSError):
        raise HTTPException(status_code=422, detail="Invalid image data") from None

    try:
        return predict_image(image, processor, model)
    except Exception as error:
        raise HTTPException(status_code=500, detail="Image analysis failed") from error
