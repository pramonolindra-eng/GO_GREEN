<?php

namespace App\Services;

use App\Exceptions\BusinessException;
use App\Models\Redemption;
use App\Models\Reward;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class RedemptionService
{
    public function __construct(private readonly PointService $points) {}

    public function redeem(User $user, Reward $reward): Redemption
    {
        return DB::transaction(function () use ($user, $reward): Redemption {
            /** @var Reward $lockedReward */
            $lockedReward = Reward::query()
                ->lockForUpdate()
                ->findOrFail($reward->id);

            if (! $lockedReward->is_active || $lockedReward->stock < 1) {
                throw new BusinessException('Stok reward habis.', 409);
            }

            /** @var User $lockedUser */
            $lockedUser = User::query()
                ->lockForUpdate()
                ->findOrFail($user->id);

            if ($lockedUser->points < $lockedReward->points_cost) {
                throw new BusinessException('Poin tidak cukup.', 409);
            }

            $lockedReward->decrement('stock');

            $redemption = Redemption::create([
                'user_id' => $lockedUser->id,
                'reward_id' => $lockedReward->id,
                'points_spent' => $lockedReward->points_cost,
                'status' => 'completed',
                'code' => $this->generateCode(),
            ]);

            $this->points->apply(
                $lockedUser,
                -$lockedReward->points_cost,
                'redeem_debit',
                $redemption,
                'Penukaran '.$lockedReward->title,
            );

            $lockedUser->appNotifications()->create([
                'title' => 'Penukaran berhasil',
                'body' => 'Reward "'.$lockedReward->title.'" berhasil ditukar. Kode: '.$redemption->code,
            ]);

            return $redemption->load('reward');
        });
    }

    private function generateCode(): string
    {
        do {
            $code = 'GG-'.Str::upper(Str::random(5));
        } while (Redemption::query()->where('code', $code)->exists());

        return $code;
    }
}
