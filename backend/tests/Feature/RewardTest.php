<?php

namespace Tests\Feature;

use App\Models\Reward;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class RewardTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed();
        $this->user = User::query()->where('email', 'rawr@gmail.com')->firstOrFail();
        Sanctum::actingAs($this->user);
    }

    public function test_index_lists_active_rewards(): void
    {
        $this->getJson('/api/rewards')
            ->assertOk()
            ->assertJsonCount(6, 'data')
            ->assertJsonPath('meta.total', 6);
    }

    public function test_rewards_can_be_filtered(): void
    {
        $this->user->forceFill(['points' => 300])->save();

        $this->getJson('/api/rewards?filter=affordable')
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->getJson('/api/rewards?filter=cheapest')
            ->assertOk()
            ->assertJsonPath('data.0.title', 'Sedotan Stainless');
    }

    public function test_redeem_reduces_points_and_stock(): void
    {
        $reward = Reward::query()->where('title', 'Tumbler Eco')->firstOrFail();

        $response = $this->postJson('/api/rewards/'.$reward->id.'/redeem');

        $response->assertCreated()
            ->assertJsonPath('data.user_points', 450)
            ->assertJsonPath('data.redemption.reward.title', 'Tumbler Eco')
            ->assertJsonPath('data.redemption.points_spent', 800);

        $this->assertStringStartsWith('GG-', $response->json('data.redemption.code'));

        $this->assertDatabaseHas('users', [
            'id' => $this->user->id,
            'points' => 450,
            'level' => 'Pemula',
        ]);
        $this->assertDatabaseHas('rewards', [
            'id' => $reward->id,
            'stock' => 19,
        ]);
        $this->assertDatabaseHas('redemptions', [
            'user_id' => $this->user->id,
            'reward_id' => $reward->id,
            'points_spent' => 800,
        ]);
        $this->assertDatabaseHas('point_transactions', [
            'user_id' => $this->user->id,
            'amount' => -800,
            'type' => 'redeem_debit',
        ]);
    }

    public function test_redeem_fails_when_points_are_not_enough(): void
    {
        $this->user->forceFill(['points' => 100])->save();
        $reward = Reward::query()->where('title', 'Voucher GoPay 20K')->firstOrFail();

        $this->postJson('/api/rewards/'.$reward->id.'/redeem')
            ->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'Poin tidak cukup.');

        $this->assertDatabaseHas('rewards', ['id' => $reward->id, 'stock' => 50]);
    }

    public function test_redeem_fails_when_stock_is_empty(): void
    {
        $reward = Reward::query()->where('title', 'Voucher GoPay 20K')->firstOrFail();
        $reward->forceFill(['stock' => 0])->save();

        $this->postJson('/api/rewards/'.$reward->id.'/redeem')
            ->assertStatus(409)
            ->assertJsonPath('message', 'Stok reward habis.');
    }

    public function test_redemption_history_lists_redeemed_reward(): void
    {
        $reward = Reward::query()->where('title', 'Tote Bag Kanvas')->firstOrFail();
        $this->postJson('/api/rewards/'.$reward->id.'/redeem')->assertCreated();

        $this->getJson('/api/redemptions')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.reward.title', 'Tote Bag Kanvas')
            ->assertJsonPath('data.0.points_spent', 400)
            ->assertJsonPath('meta.total', 1);
    }
}
