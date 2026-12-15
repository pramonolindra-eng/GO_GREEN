<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $paginator = $request->user()
            ->appNotifications()
            ->latest()
            ->paginate((int) ($validated['per_page'] ?? 20));

        return $this->paginated($paginator, NotificationResource::class, $request);
    }

    public function markRead(Request $request, int $notification): JsonResponse
    {
        $item = $request->user()
            ->appNotifications()
            ->findOrFail($notification);

        if ($item->read_at === null) {
            $item->update(['read_at' => now()]);
        }

        return $this->success(
            (new NotificationResource($item))->resolve($request),
            'Notifikasi ditandai sudah dibaca.',
        );
    }
}
