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
            'points' => (int) $this->points,
            'status' => $this->status,
            'date' => DateLabel::format($this->created_at),
            'created_at' => $this->created_at?->toIso8601String(),
            'description' => $this->description,
            'icon' => $this->category?->icon ?? '♻️',
            'photo_url' => $this->photo_path
                ? asset('storage/'.$this->photo_path)
                : null,
            'weight_kg' => $this->weight_kg !== null
                ? (float) $this->weight_kg
                : null,
            'rejection_reason' => $this->rejection_reason,
        ];
    }
}
