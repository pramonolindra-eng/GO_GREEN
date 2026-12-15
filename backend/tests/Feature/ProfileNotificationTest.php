<?php

namespace Tests\Feature;

use App\Models\AppNotification;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProfileNotificationTest extends TestCase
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

    public function test_profile_can_be_updated(): void
    {
        $this->patchJson('/api/profile', [
            'name' => 'Fernando Baru',
            'email' => 'fernando.baru@example.com',
        ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Fernando Baru')
            ->assertJsonPath('data.email', 'fernando.baru@example.com');

        $this->assertDatabaseHas('users', [
            'id' => $this->user->id,
            'name' => 'Fernando Baru',
            'email' => 'fernando.baru@example.com',
        ]);
    }

    public function test_profile_update_rejects_duplicate_email(): void
    {
        User::factory()->create(['email' => 'sudah-dipakai@example.com']);

        $this->patchJson('/api/profile', [
            'name' => 'Fernando',
            'email' => 'sudah-dipakai@example.com',
        ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('email');
    }

    public function test_change_password_validates_current_password(): void
    {
        $this->patchJson('/api/profile/password', [
            'current_password' => 'salah',
            'password' => 'password-baru',
            'password_confirmation' => 'password-baru',
        ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('current_password');

        $this->patchJson('/api/profile/password', [
            'current_password' => 'password',
            'password' => 'password-baru',
            'password_confirmation' => 'password-baru',
        ])
            ->assertOk();

        $this->assertTrue(Hash::check('password-baru', $this->user->fresh()->password));
    }

    public function test_notifications_can_be_listed_and_marked_read(): void
    {
        $response = $this->getJson('/api/notifications');

        $response->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.read_at', null);

        $notificationId = $response->json('data.0.id');

        $this->patchJson('/api/notifications/'.$notificationId.'/read')
            ->assertOk()
            ->assertJsonPath('data.id', $notificationId);

        $this->assertNotNull(AppNotification::query()->findOrFail($notificationId)->read_at);
    }

    public function test_user_cannot_read_another_users_notification(): void
    {
        $other = User::factory()->create();
        $notification = $other->appNotifications()->create([
            'title' => 'Milik orang lain',
            'body' => 'Jangan dibaca',
        ]);

        $this->patchJson('/api/notifications/'.$notification->id.'/read')
            ->assertNotFound();
    }
}
