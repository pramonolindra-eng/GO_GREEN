<?php

namespace App\Services;

use App\Models\PointTransaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Model;

class PointService
{
    /**
     * Terapkan perubahan saldo poin + catat ledger.
     */
    public function apply(
        User $user,
        int $amount,
        string $type,
        ?Model $reference = null,
        ?string $description = null,
    ): void {
        $user->forceFill([
            'points' => (int) $user->points + $amount,
        ])->save();

        $user->pointTransactions()->create([
            'amount' => $amount,
            'type' => $type,
            'reference_type' => $reference?->getMorphClass(),
            'reference_id' => $reference?->getKey(),
            'description' => $description,
        ]);

        $this->syncLevel($user);
    }

    public function credit(
        User $user,
        int $amount,
        ?Model $reference = null,
        ?string $description = null,
    ): void {
        $this->apply($user, $amount, 'activity_credit', $reference, $description);
    }

    public function syncLevel(User $user): void
    {
        $user->forceFill([
            'level' => self::levelFor((int) $user->points),
        ])->save();
    }

    public static function levelFor(int $points): string
    {
        if ($points >= 1000) {
            return 'Eco Warrior';
        }

        if ($points >= 500) {
            return 'Penjaga Bumi';
        }

        return 'Pemula';
    }

    public function ledgerBalance(User $user): int
    {
        return (int) PointTransaction::query()
            ->where('user_id', $user->id)
            ->sum('amount');
    }
}
