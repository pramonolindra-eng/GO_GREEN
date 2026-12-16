from PIL import Image
import pytest

from app.main import LABEL_CATEGORY, map_category, normalize_label, perceptual_hash


def test_supported_labels_map_to_application_categories():
    assert map_category("brown-glass") == "kaca"
    assert map_category("biological") == "organik"
    assert map_category("battery") == "elektronik"
    assert map_category("cardboard") == "kertas"
    assert map_category("plastic") == "plastik"
    assert map_category("shoes") == "lainnya"


def test_unmapped_model_label_is_not_guessed():
    with pytest.raises(ValueError):
        map_category("unknown-item")


def test_small_image_requires_resubmission_quality_signal():
    from app.main import image_quality

    score, blurry, reason = image_quality(Image.new("RGB", (320, 320), "white"))
    assert score == 0
    assert blurry is True
    assert reason == "low_resolution"


def test_perceptual_hash_is_stable_and_64_bits():
    image = Image.new("RGB", (640, 640), "white")
    value = perceptual_hash(image)
    assert len(value) == 16
    assert value == perceptual_hash(image.copy())
