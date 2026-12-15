<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Article extends Model
{
    protected $fillable = [
        'title',
        'slug',
        'category',
        'read_time_minutes',
        'image_emoji',
        'image_path',
        'content',
        'published_at',
    ];

    protected function casts(): array
    {
        return [
            'read_time_minutes' => 'integer',
            'published_at' => 'datetime',
        ];
    }

    public function bookmarks(): HasMany
    {
        return $this->hasMany(Bookmark::class);
    }
}
