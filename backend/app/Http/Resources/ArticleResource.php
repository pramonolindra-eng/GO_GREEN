<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ArticleResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'slug' => $this->slug,
            'category' => $this->category,
            'readTime' => $this->read_time_minutes.' menit',
            'read_time_minutes' => (int) $this->read_time_minutes,
            'image' => $this->image_emoji,
            'image_url' => $this->image_path
                ? asset('storage/'.$this->image_path)
                : null,
            'content' => $this->content,
            'published_at' => $this->published_at?->toIso8601String(),
            'is_bookmarked' => $this->relationLoaded('bookmarks')
                ? $this->bookmarks->isNotEmpty()
                : false,
        ];
    }
}
