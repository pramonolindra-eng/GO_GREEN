<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreActivityRequest;
use App\Http\Resources\ActivityResource;
use App\Jobs\VerifyActivity;
use App\Models\Activity;
use App\Models\Category;
use App\Support\ApiResponse;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Throwable;

class ActivityController extends Controller
{
    use ApiResponse;

    public function categories(Request $request): JsonResponse
    {
        $categories = Category::query()->where('is_active', true)->orderBy('id')->get([
            'id', 'name', 'slug', 'icon', 'base_points',
        ]);

        return $this->success($categories);
    }

    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['nullable', 'in:approved,processing,rejected,resubmit_required,failed'],
            'search' => ['nullable', 'string', 'max:100'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $query = $request->user()->activities()->with('category')->latest();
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

        return $this->paginated($query->paginate((int) ($validated['per_page'] ?? 20)), ActivityResource::class, $request);
    }

    public function store(StoreActivityRequest $request): JsonResponse
    {
        $data = $request->validated();
        $user = $request->user();
        $category = Category::query()->where('is_active', true)->findOrFail($data['category_id']);
        $photo = $request->file('photo');
        $hash = hash('sha256', $photo->getContent());
        $photoPath = $photo->store('activities/'.$user->id, 'public');

        try {
            $activity = DB::transaction(function () use ($data, $user, $category, $hash, $photoPath): Activity {
                $duplicate = Activity::query()->where('image_sha256', $hash)->lockForUpdate()->first();

                return $user->activities()->create([
                    'category_id' => $category->id,
                    'description' => $data['description'],
                    'weight_kg' => $data['weight_kg'] ?? null,
                    'photo_path' => $photoPath,
                    'points' => 0,
                    'status' => $duplicate === null ? 'processing' : 'rejected',
                    'rejection_reason' => $duplicate === null ? null : 'Foto ini sudah pernah digunakan untuk pengajuan.',
                    'captured_at' => $data['captured_at'],
                    'latitude' => $data['latitude'],
                    'longitude' => $data['longitude'],
                    'location_accuracy_m' => $data['location_accuracy_m'],
                    'location_captured_at' => $data['location_captured_at'],
                    'image_sha256' => $duplicate === null ? $hash : null,
                    'duplicate_of_activity_id' => $duplicate?->id,
                ]);
            });
        } catch (QueryException $exception) {
            $duplicate = Activity::query()->where('image_sha256', $hash)->first();
            if ($duplicate === null) {
                report($exception);
                throw $exception;
            }

            $activity = $user->activities()->create([
                'category_id' => $category->id,
                'description' => $data['description'],
                'weight_kg' => $data['weight_kg'] ?? null,
                'photo_path' => $photoPath,
                'points' => 0,
                'status' => 'rejected',
                'rejection_reason' => 'Foto ini sudah pernah digunakan untuk pengajuan.',
                'captured_at' => $data['captured_at'],
                'latitude' => $data['latitude'],
                'longitude' => $data['longitude'],
                'location_accuracy_m' => $data['location_accuracy_m'],
                'location_captured_at' => $data['location_captured_at'],
                'image_sha256' => null,
                'duplicate_of_activity_id' => $duplicate->id,
            ]);
        } catch (Throwable $exception) {
            report($exception);
            throw $exception;
        }

        $user->appNotifications()->create([
            'title' => $activity->status === 'processing' ? 'Analisis dimulai' : 'Foto terindikasi duplikat',
            'body' => $activity->status === 'processing'
                ? 'Foto sedang diperiksa otomatis. Poin hanya ditambahkan jika pengajuan disetujui.'
                : $activity->rejection_reason,
        ]);

        if ($activity->status === 'processing') {
            try {
                VerifyActivity::dispatch($activity->id)->afterCommit();
            } catch (Throwable $exception) {
                report($exception);
                $activity->forceFill([
                    'status' => 'failed',
                    'points' => 0,
                    'rejection_reason' => 'Pengajuan gagal masuk antrean analisis. Silakan coba lagi.',
                ])->save();
                $user->appNotifications()->create([
                    'title' => 'Analisis pengajuan gagal',
                    'body' => $activity->rejection_reason,
                ]);
            }
        }

        return $this->success(
            (new ActivityResource($activity->fresh()->load('category')))->resolve($request),
            $activity->status === 'rejected' ? 'Foto terindikasi duplikat.' : 'Foto diterima dan sedang dianalisis.',
            201,
        );
    }

    public function show(Request $request, Activity $activity): JsonResponse
    {
        abort_unless($activity->user_id === $request->user()->id, 403, 'Kamu tidak punya akses ke aktivitas ini.');

        return $this->success((new ActivityResource($activity->load('category')))->resolve($request));
    }
}
