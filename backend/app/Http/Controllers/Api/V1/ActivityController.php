<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ActivityResource;
use App\Models\Activity;
use App\Models\Category;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ActivityController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['nullable', 'in:pending,verified,rejected'],
            'search' => ['nullable', 'string', 'max:100'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $user = $request->user();
        $query = $user->activities()->with('category')->latest();

        if (! empty($validated['status'])) {
            $query->where('status', $validated['status']);
        }

        if (! empty($validated['search'])) {
            $search = $validated['search'];
            $query->where(function ($sub) use ($search): void {
                $sub->where('description', 'like', "%{$search}%")
                    ->orWhereHas('category', fn ($category) => $category->where('name', 'like', "%{$search}%"));
            });
        }

        $paginator = $query->paginate((int) ($validated['per_page'] ?? 20));

        return $this->paginated($paginator, ActivityResource::class, $request);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'photo' => [
                'required',
                'image',
                'mimes:jpg,jpeg,png,webp',
                'max:5120',
                'dimensions:min_width=640,min_height=640',
            ],
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'description' => ['required', 'string', 'min:5', 'max:1000'],
            'weight_kg' => ['nullable', 'numeric', 'gt:0', 'max:1000'],
        ]);

        $user = $request->user();
        $category = Category::query()
            ->where('is_active', true)
            ->findOrFail($data['category_id']);

        $photoPath = $request->file('photo')->store(
            'activities/'.$user->id,
            'public',
        );

        /** @var Activity $activity */
        $activity = $user->activities()->create([
            'category_id' => $category->id,
            'description' => $data['description'],
            'weight_kg' => $data['weight_kg'] ?? null,
            'photo_path' => $photoPath,
            'points' => $category->base_points,
            'status' => 'pending',
        ]);

        $user->appNotifications()->create([
            'title' => 'Aktivitas dikirim',
            'body' => 'Aktivitas '.$category->name.' kamu sedang menunggu verifikasi.',
        ]);

        return $this->success(
            (new ActivityResource($activity->load('category')))->resolve($request),
            'Aktivitas berhasil dikirim.',
            201,
        );
    }

    public function show(Request $request, Activity $activity): JsonResponse
    {
        abort_unless($activity->user_id === $request->user()->id, 403, 'Kamu tidak punya akses ke aktivitas ini.');

        return $this->success(
            (new ActivityResource($activity->load('category')))->resolve($request),
        );
    }
}
