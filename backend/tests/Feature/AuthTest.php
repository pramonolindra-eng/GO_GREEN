<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed();
    }

    public function test_health_endpoint_is_public(): void
    {
        $this->getJson('/api/health')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', 'ok');
    }

    public function test_demo_user_can_login(): void
    {
        $response = $this->postJson('/api/auth/login', [
            'email' => 'rawr@gmail.com',
            'password' => 'password',
        ]);

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.email', 'rawr@gmail.com')
            ->assertJsonPath('data.user.points', 1250)
            ->assertJsonPath('data.user.level', 'Eco Warrior');

        $this->assertNotEmpty($response->json('data.token'));
    }

    public function test_login_fails_with_wrong_password(): void
    {
        $this->postJson('/api/auth/login', [
            'email' => 'rawr@gmail.com',
            'password' => 'salah',
        ])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonValidationErrors('email');
    }

    public function test_register_creates_user_and_token(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => 'Pengguna Baru',
            'email' => 'baru@example.com',
            'password' => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.user.points', 0)
            ->assertJsonPath('data.user.level', 'Pemula');

        $token = $response->json('data.token');
        $this->assertNotEmpty($token);

        $this->withToken($token)
            ->getJson('/api/auth/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'baru@example.com');

        $this->assertDatabaseHas('users', [
            'email' => 'baru@example.com',
            'points' => 0,
            'level' => 'Pemula',
        ]);
    }

    public function test_me_requires_authentication(): void
    {
        $this->getJson('/api/auth/me')
            ->assertUnauthorized()
            ->assertJsonPath('success', false);
    }

    public function test_logout_revokes_current_token(): void
    {
        $login = $this->postJson('/api/auth/login', [
            'email' => 'rawr@gmail.com',
            'password' => 'password',
        ]);
        $token = $login->json('data.token');

        $this->withToken($token)->postJson('/api/auth/logout')->assertNoContent();

        $this->app['auth']->forgetGuards();

        $this->withToken($token)->getJson('/api/auth/me')->assertUnauthorized();
    }

    public function test_forgot_password_sends_reset_link(): void
    {
        $this->postJson('/api/auth/forgot-password', [
            'email' => 'rawr@gmail.com',
        ])
            ->assertOk()
            ->assertJsonPath('success', true);
    }

    public function test_password_can_be_reset_with_valid_token(): void
    {
        $user = User::factory()->create([
            'email' => 'reset@example.com',
            'password' => 'password-lama',
        ]);

        $token = Password::broker()->createToken($user);

        $this->postJson('/api/auth/reset-password', [
            'email' => 'reset@example.com',
            'token' => $token,
            'password' => 'password-baru',
            'password_confirmation' => 'password-baru',
        ])
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertTrue(Hash::check('password-baru', $user->fresh()->password));
    }

    public function test_reset_password_rejects_invalid_token(): void
    {
        User::factory()->create([
            'email' => 'reset2@example.com',
            'password' => 'password-lama',
        ]);

        $this->postJson('/api/auth/reset-password', [
            'email' => 'reset2@example.com',
            'token' => 'token-palsu',
            'password' => 'password-baru',
            'password_confirmation' => 'password-baru',
        ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('email');
    }
}
