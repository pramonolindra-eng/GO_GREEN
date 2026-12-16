<?php

namespace App\Jobs;

use App\Models\Activity;
use App\Models\User;
use App\Services\ActivityVerificationService;
use App\Services\PointService;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\DB;
use Throwable;

class VerifyActivity implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 1;

    public int $timeout = 60;

    public function __construct(public int $activityId) {}

    public function handle(ActivityVerificationService $verification, PointService $points): void
    {
        $activity = Activity::query()->with(['category', 'user'])->find($this->activityId);
        if ($activity === null || $activity->status !== 'processing') {
            return;
        }

        try {
            $result = $verification->analyze($activity);
        } catch (Throwable $exception) {
            report($exception);
            $this->finish($activity->id, 'failed', 'Analisis otomatis gagal. Silakan coba lagi nanti.');

            return;
        }

        DB::transaction(function () use ($activity, $result, $points): void {
            $locked = Activity::query()->with('category')->lockForUpdate()->find($activity->id);
            if ($locked === null || $locked->status !== 'processing') {
                return;
            }

            $similar = Activity::query()->whereNotNull('perceptual_hash')->where('id', '!=', $locked->id)
                ->get(['id', 'perceptual_hash'])
                ->first(fn (Activity $candidate): bool => $this->hammingDistance(
                    (string) $candidate->perceptual_hash,
                    (string) $result['perceptual_hash'],
                ) <= 4);

            $status = match (true) {
                $similar !== null => 'rejected',
                $result['is_blurry'] => 'resubmit_required',
                $result['confidence'] < (float) config('services.ml.minimum_confidence', 0.75) => 'resubmit_required',
                $result['predicted_category'] !== $locked->category->slug => 'rejected',
                default => 'approved',
            };

            $reason = match ($status) {
                'resubmit_required' => $result['is_blurry']
                    ? 'Foto buram atau kurang jelas. Ambil ulang dengan pencahayaan yang cukup.'
                    : 'Hasil klasifikasi belum cukup yakin. Ambil ulang foto yang lebih jelas.',
                'rejected' => $similar !== null
                    ? 'Foto sangat mirip dengan pengajuan yang pernah dikirim.'
                    : 'Kategori pada foto tidak sesuai dengan kategori yang dipilih.',
                default => null,
            };

            $locked->forceFill([
                'status' => $status,
                'points' => $status === 'approved' ? (int) $locked->category->base_points : 0,
                'verified_at' => $status === 'approved' ? now() : null,
                'rejection_reason' => $reason,
                'prediction_label' => $result['prediction_label'],
                'predicted_category' => $result['predicted_category'],
                'prediction_confidence' => $result['confidence'],
                'image_blur_score' => $result['blur_score'],
                'perceptual_hash' => $result['perceptual_hash'],
                'ml_model_version' => $result['model_version'],
            ])->save();

            if ($status === 'approved') {
                $user = User::query()->lockForUpdate()->findOrFail($locked->user_id);
                $user->forceFill([
                    'total_weight_kg' => (float) $user->total_weight_kg + (float) ($locked->weight_kg ?? 0),
                ])->save();
                $points->credit($user, (int) $locked->points, $locked, 'Kredit pengajuan sampah yang disetujui otomatis.');
            }

            $locked->user->appNotifications()->create([
                'title' => match ($status) {
                    'approved' => 'Pengajuan disetujui',
                    'rejected' => 'Pengajuan ditolak',
                    'resubmit_required' => 'Foto perlu diambil ulang',
                    default => 'Status pengajuan diperbarui',
                },
                'body' => $reason ?? 'Pengajuan sampah kamu disetujui. Poin sudah ditambahkan ke saldo.',
            ]);
        });
    }

    private function hammingDistance(string $left, string $right): int
    {
        if (strlen($left) !== 16 || strlen($right) !== 16 || ! ctype_xdigit($left) || ! ctype_xdigit($right)) {
            return PHP_INT_MAX;
        }

        $distance = 0;
        for ($index = 0; $index < 16; $index++) {
            $xor = hexdec($left[$index]) ^ hexdec($right[$index]);
            $distance += substr_count(decbin($xor), '1');
            if ($distance > 4) {
                return $distance;
            }
        }

        return $distance;
    }

    public function failed(?Throwable $exception): void
    {
        $this->finish($this->activityId, 'failed', 'Analisis otomatis gagal diproses.');
    }

    private function finish(int $activityId, string $status, string $reason): void
    {
        DB::transaction(function () use ($activityId, $status, $reason): void {
            $activity = Activity::query()->lockForUpdate()->find($activityId);
            if ($activity === null || $activity->status !== 'processing') {
                return;
            }
            $activity->forceFill(['status' => $status, 'points' => 0, 'rejection_reason' => $reason])->save();
            $activity->user->appNotifications()->create(['title' => 'Analisis pengajuan gagal', 'body' => $reason]);
        });
    }
}
