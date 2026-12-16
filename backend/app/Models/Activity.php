<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Activity extends Model
{
    protected $fillable = [
        'user_id', 'category_id', 'description', 'weight_kg', 'photo_path', 'points',
        'status', 'rejection_reason', 'verified_at', 'captured_at', 'latitude', 'longitude',
        'location_accuracy_m', 'location_captured_at', 'image_sha256', 'perceptual_hash', 'duplicate_of_activity_id',
        'prediction_label', 'predicted_category', 'prediction_confidence', 'image_blur_score',
        'ml_model_version',
    ];

    protected function casts(): array
    {
        return [
            'weight_kg' => 'float',
            'points' => 'integer',
            'verified_at' => 'datetime',
            'captured_at' => 'datetime',
            'latitude' => 'float',
            'longitude' => 'float',
            'location_accuracy_m' => 'float',
            'location_captured_at' => 'datetime',
            'prediction_confidence' => 'float',
            'image_blur_score' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function duplicateOf(): BelongsTo
    {
        return $this->belongsTo(self::class, 'duplicate_of_activity_id');
    }
}
