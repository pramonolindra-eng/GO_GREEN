<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'points' => (int) $this->points,
            'level' => $this->level,
            'total_activities' => (int) ($this->activities_count ?? $this->activities()->count()),
            'total_weight_kg' => (float) $this->total_weight_kg,
            'avatar_url' => $this->avatar_path
                ? asset('storage/'.$this->avatar_path)
                : null,
        ];
    }
}
