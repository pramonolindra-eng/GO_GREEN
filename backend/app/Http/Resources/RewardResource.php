<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RewardResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $user = $request->user();

        return [
            'id' => $this->id,
            'title' => $this->title,
            'points' => (int) $this->points_cost,
            'stock' => (int) $this->stock,
            'image' => $this->image_emoji,
            'image_url' => $this->image_path
                ? asset('storage/'.$this->image_path)
                : null,
            'description' => $this->description,
            'can_redeem' => $user !== null
                && $this->stock > 0
                && $user->points >= $this->points_cost,
        ];
    }
}
