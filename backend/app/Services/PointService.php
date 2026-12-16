<?php

namespace App\Services;

use App\Models\PointTransaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Model;

class PointService
{
    public function apply(
        User $user,
        int $amount,
        string $type,
        ?Model $reference = null,
        ?string $description = null,
    ): void {
        $user->forceFill(['points' => (int) $user->points + $amount])->save();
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
        if ($reference !== null && PointTransaction::query()
            ->where('user_id', $user->id)
            ->where('type', 'activity_credit')
            ->where('reference_type', $reference->getMorphClass())
            ->where('reference_id', $reference->getKey())
            ->exists()) {
            return;
        }

        $this->apply($user, $amount, 'activity_credit', $reference, $description);
    }

    public function syncLevel(User $user): void
    {
        $user->forceFill(['level' => self::levelFor((int) $user->points)])->save();
    }

    public static function levelFor(int $points): string
    {
        return match (true) {
            $points >= 1000 => 'Eco Warrior',
            $points >= 500 => 'Penjaga Bumi',
            default => 'Pemula',
        };
    }

    public function ledgerBalance(User $user): int
    {
        return (int) PointTransaction::query()->where('user_id', $user->id)->sum('amount');
    }
}
