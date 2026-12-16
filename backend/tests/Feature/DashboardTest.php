<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed();
        Sanctum::actingAs(User::query()->where('email', 'rawr@gmail.com')->firstOrFail());
    }

    public function test_dashboard_returns_user_stats_and_recent_activities(): void
    {
        $response = $this->getJson('/api/dashboard');

        $response->assertOk()
            ->assertJsonPath('data.user.points', 1250)
            ->assertJsonPath('data.user.level', 'Eco Warrior')
            ->assertJsonPath('data.user.total_activities', 5)
            ->assertJsonPath('data.stats.total_activities', 5)
            ->assertJsonPath('data.stats.verified', 3)
            ->assertJsonPath('data.stats.pending', 0)
            ->assertJsonPath('data.stats.resubmit_required', 1)
            ->assertJsonPath('data.stats.rejected', 1)
            ->assertJsonCount(3, 'data.recent_activities');
    }

    public function test_dashboard_requires_authentication(): void
    {
        $this->app['auth']->forgetGuards();

        $this->getJson('/api/dashboard')->assertUnauthorized();
    }
}
