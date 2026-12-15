<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\RedemptionResource;
use App\Http\Resources\RewardResource;
use App\Models\Reward;
use App\Services\RedemptionService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RewardController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'filter' => ['nullable', 'in:affordable,cheapest'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $query = Reward::query()->where('is_active', true);

        if (! empty($validated['search'])) {
            $search = $validated['search'];
            $query->where(function ($sub) use ($search): void {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%");
            });
        }

        if (($validated['filter'] ?? null) === 'affordable') {
            $query->where('points_cost', '<=', $request->user()->points);
        }

        if (($validated['filter'] ?? null) === 'cheapest') {
            $query->orderBy('points_cost');
        } else {
            $query->latest();
        }

        $paginator = $query->paginate((int) ($validated['per_page'] ?? 20));

        return $this->paginated($paginator, RewardResource::class, $request);
    }

    public function show(Request $request, Reward $reward): JsonResponse
    {
        abort_unless($reward->is_active, 404, 'Reward tidak ditemukan.');

        return $this->success(
            (new RewardResource($reward))->resolve($request),
        );
    }

    public function redeem(
        Request $request,
        Reward $reward,
        RedemptionService $redemptions,
    ): JsonResponse {
        $redemption = $redemptions->redeem($request->user(), $reward);

        return $this->success([
            'redemption' => (new RedemptionResource($redemption))->resolve($request),
            'user_points' => (int) $request->user()->fresh()->points,
        ], 'Reward berhasil ditukar.', 201);
    }
}
