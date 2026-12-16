<?php

namespace App\Services;

use App\Models\Activity;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

class ActivityVerificationService
{
    /** @return array{prediction_label: string, predicted_category: string, confidence: float, blur_score: float, perceptual_hash: string, is_blurry: bool, model_version: string} */
    public function analyze(Activity $activity): array
    {
        $bytes = Storage::disk('public')->get($activity->photo_path);
        $response = Http::timeout((int) config('services.ml.timeout', 45))
            ->attach('file', $bytes, basename($activity->photo_path))
            ->post(rtrim((string) config('services.ml.url'), '/').'/predict');
        $response->throw();

        $data = $response->json();
        if (! is_array($data)
            || ! is_string($data['prediction_label'] ?? null)
            || ! is_string($data['predicted_category'] ?? null)
            || ! is_numeric($data['confidence'] ?? null)
            || ! is_numeric($data['blur_score'] ?? null)
            || ! preg_match('/^[a-f0-9]{16}$/', (string) ($data['perceptual_hash'] ?? ''))
            || ! is_bool($data['is_blurry'] ?? null)
            || ! is_string($data['model_version'] ?? null)) {
            throw new RuntimeException('Respons ML tidak sesuai kontrak.');
        }

        $confidence = (float) $data['confidence'];
        if ($confidence < 0 || $confidence > 1) {
            throw new RuntimeException('Confidence ML di luar rentang yang valid.');
        }

        return [
            'prediction_label' => $data['prediction_label'],
            'predicted_category' => $data['predicted_category'],
            'confidence' => $confidence,
            'blur_score' => (float) $data['blur_score'],
            'perceptual_hash' => $data['perceptual_hash'],
            'is_blurry' => $data['is_blurry'],
            'model_version' => $data['model_version'],
        ];
    }
}
