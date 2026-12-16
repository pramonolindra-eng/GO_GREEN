<?php

namespace App\Http\Resources;

use App\Support\DateLabel;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ActivityResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category' => $this->category?->name ?? '',
            'category_id' => $this->category_id,
            'category_slug' => $this->category?->slug,
            'points' => (int) $this->points,
            'status' => $this->status,
            'date' => DateLabel::format($this->created_at),
            'created_at' => $this->created_at?->toIso8601String(),
            'description' => $this->description,
            'icon' => $this->category?->icon ?? '♻️',
            'photo_url' => $this->photo_path ? asset('storage/'.$this->photo_path) : null,
            'weight_kg' => $this->weight_kg !== null ? (float) $this->weight_kg : null,
            'rejection_reason' => $this->rejection_reason,
            'captured_at' => $this->captured_at?->toIso8601String(),
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            'location_accuracy_m' => $this->location_accuracy_m,
            'location_captured_at' => $this->location_captured_at?->toIso8601String(),
            'prediction_label' => $this->prediction_label,
            'predicted_category' => $this->predicted_category,
            'prediction_confidence' => $this->prediction_confidence,
            'image_blur_score' => $this->image_blur_score,
            'ml_model_version' => $this->ml_model_version,
            'duplicate_of_activity_id' => $this->duplicate_of_activity_id,
        ];
    }
}
