<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Category extends Model
{
    protected $fillable = [
        'name',
        'slug',
        'icon',
        'points_per_kg',
        'base_points',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'points_per_kg' => 'float',
            'base_points' => 'integer',
            'is_active' => 'boolean',
        ];
    }

    public function activities(): HasMany
    {
        return $this->hasMany(Activity::class);
    }
}
