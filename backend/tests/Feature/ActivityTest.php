<?php

namespace Tests\Feature;

use App\Models\Activity;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ActivityTest extends TestCase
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

    public function test_index_lists_own_activities_with_meta(): void
    {
        $this->getJson('/api/activities')
            ->assertOk()
            ->assertJsonCount(5, 'data')
            ->assertJsonPath('meta.total', 5)
            ->assertJsonPath('meta.current_page', 1)
            ->assertJsonPath('meta.last_page', 1);
    }

    public function test_index_filters_by_status_and_search(): void
    {
        $this->getJson('/api/activities?status=approved')
            ->assertOk()
            ->assertJsonCount(3, 'data');

        $this->getJson('/api/activities?search=kompos')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.description', 'Kompos sampah dapur');
    }

    public function test_upload_activity_requires_valid_photo(): void
    {
        $small = UploadedFile::fake()->createWithContent(
            'kecil.png',
            base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='),
        );

        $this->post('/api/activities', [
            'photo' => $small,
            'category_id' => 1,
            'description' => 'Foto terlalu kecil',
        ], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('photo');
    }

    public function test_upload_activity_stores_photo_and_starts_processing_without_points(): void
    {
        Queue::fake();
        Storage::fake('public');

        $photo = UploadedFile::fake()->createWithContent(
            'aktivitas.png',
            file_get_contents(base_path('tests/Fixtures/activity.png')),
        );

        $response = $this->post('/api/activities', [
            'photo' => $photo,
            'category_id' => 1,
            'description' => 'Mengumpulkan botol plastik di kantor',
            'weight_kg' => 1.25,
            'captured_at' => now()->subSeconds(2)->toIso8601String(),
            'latitude' => -6.2,
            'longitude' => 106.8,
            'location_accuracy_m' => 10,
            'location_captured_at' => now()->subSeconds(1)->toIso8601String(),
        ], ['Accept' => 'application/json']);

        $response->assertCreated()
            ->assertJsonPath('data.status', 'processing')
            ->assertJsonPath('data.points', 0)
            ->assertJsonPath('data.category', 'Plastik');

        $activity = Activity::query()->latest('id')->firstOrFail();
        $this->assertSame($this->user->id, $activity->user_id);
        $this->assertNotNull($activity->photo_path);
        Storage::disk('public')->assertExists($activity->photo_path);
    }

    public function test_user_cannot_view_another_users_activity(): void
    {
        $activity = Activity::query()->firstOrFail();
        $other = User::factory()->create();

        Sanctum::actingAs($other);

        $this->getJson('/api/activities/'.$activity->id)
            ->assertForbidden();
    }

    public function test_activity_detail_returns_expected_fields(): void
    {
        $activity = Activity::query()->where('status', 'approved')->firstOrFail();

        $this->getJson('/api/activities/'.$activity->id)
            ->assertOk()
            ->assertJsonPath('data.id', $activity->id)
            ->assertJsonPath('data.status', 'approved')
            ->assertJsonPath('data.category', 'Plastik');
    }
}
