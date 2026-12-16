<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ActivityResource;
use App\Http\Resources\UserResource;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use ApiResponse;

    public function __invoke(Request $request): JsonResponse
    {
        $user = $request->user()->loadCount('activities');
        $activities = $user->activities();

        $stats = [
            'total_activities' => (int) $user->activities_count,
            'total_weight_kg' => (float) $user->total_weight_kg,
            'approved' => (clone $activities)->where('status', 'approved')->count(),
            'processing' => (clone $activities)->where('status', 'processing')->count(),
            'resubmit_required' => (clone $activities)->where('status', 'resubmit_required')->count(),
            'rejected' => (clone $activities)->where('status', 'rejected')->count(),
            'failed' => (clone $activities)->where('status', 'failed')->count(),
            'verified' => (clone $activities)->where('status', 'approved')->count(),
            'pending' => (clone $activities)->where('status', 'processing')->count(),
        ];
        $recent = $user->activities()->with('category')->latest()->limit(3)->get()
            ->map(fn ($activity) => (new ActivityResource($activity))->resolve($request))
            ->all();

        return $this->success([
            'user' => (new UserResource($user))->resolve($request),
            'stats' => $stats,
            'recent_activities' => $recent,
        ]);
    }
}
