<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RedemptionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'reward' => $this->relationLoaded('reward')
                ? (new RewardResource($this->reward))->resolve($request)
                : null,
            'points_spent' => (int) $this->points_spent,
            'status' => $this->status,
            'code' => $this->code,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
