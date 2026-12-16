<?php

namespace Tests\Feature;

use App\Jobs\VerifyActivity;
use App\Models\Activity;
use App\Models\User;
use App\Services\ActivityVerificationService;
use App\Services\PointService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ActivityVerificationTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed();
        $this->user = User::query()->where('email', 'rawr@gmail.com')->firstOrFail();
        Sanctum::actingAs($this->user);
        Storage::fake('public');
    }

    private function distinctPhoto(string $tag): UploadedFile
    {
        $png = file_get_contents(base_path('tests/Fixtures/activity.png'));
        $iend = strpos($png, 'IEND');
        $data = "go-green\0".$tag;
        $type = 'tEXt';
        $chunk = pack('N', strlen($data)).$type.$data.pack('N', crc32($type.$data));
        $offset = $iend - 4;
        $png = substr($png, 0, $offset).$chunk.substr($png, $offset);

        return UploadedFile::fake()->createWithContent('capture-'.$tag.'.png', $png);
    }

    private function payload(array $overrides = []): array
    {
        return array_merge([
            'photo' => new UploadedFile(base_path('tests/Fixtures/activity.png'), 'activity.png', 'image/png', null, true),
            'category_id' => 1,
            'description' => 'Mengumpulkan sampah plastik di sekitar rumah',
            'captured_at' => now()->subSeconds(2)->toIso8601String(),
            'latitude' => -6.2,
            'longitude' => 106.8,
            'location_accuracy_m' => 12.5,
            'location_captured_at' => now()->subSeconds(1)->toIso8601String(),
        ], $overrides);
    }

    public function test_upload_requires_gps_and_capture_metadata_and_queues_processing(): void
    {
        Queue::fake();
        $this->postJson('/api/activities', $this->payload(['latitude' => null]))
            ->assertUnprocessable()->assertJsonValidationErrors(['latitude']);

        $this->postJson('/api/activities', $this->payload(['captured_at' => null]))
            ->assertUnprocessable()->assertJsonValidationErrors(['captured_at']);

        $response = $this->postJson('/api/activities', $this->payload());
        $response->assertCreated()->assertJsonPath('data.status', 'processing')->assertJsonPath('data.points', 0);
        $activity = Activity::query()->findOrFail($response->json('data.id'));
        $this->assertNotNull($activity->captured_at);
        $this->assertSame(-6.2, $activity->latitude);
        $this->assertSame(0, $activity->points);
        Queue::assertPushed(VerifyActivity::class);
    }

    public function test_exact_duplicate_photo_is_rejected_without_points(): void
    {
        Queue::fake();
        $this->postJson('/api/activities', $this->payload())->assertCreated();
        $response = $this->postJson('/api/activities', $this->payload());
        $response->assertCreated()->assertJsonPath('data.status', 'rejected')->assertJsonPath('data.points', 0);
        $activity = Activity::query()->findOrFail($response->json('data.id'));
        $this->assertNotNull($activity->duplicate_of_activity_id);
        Queue::assertPushed(VerifyActivity::class, 1);
    }

    public function test_matching_prediction_approves_and_credits_once_even_if_job_replayed(): void
    {
        Http::fake(['*/predict' => Http::response([
            'prediction_label' => 'plastic', 'predicted_category' => 'plastik', 'confidence' => .96,
            'blur_score' => 130, 'perceptual_hash' => '1111111111111111', 'is_blurry' => false, 'model_version' => 'test-model',
        ])]);
        $this->postJson('/api/activities', $this->payload())->assertCreated();
        $activity = Activity::query()->latest('id')->firstOrFail();
        $job = new VerifyActivity($activity->id);
        $job->handle(app(ActivityVerificationService::class), app(PointService::class));
        $pointsAfter = $this->user->fresh()->points;
        $job->handle(app(ActivityVerificationService::class), app(PointService::class));

        $this->assertSame('approved', $activity->fresh()->status);
        $this->assertSame(20, $activity->fresh()->points);
        $this->assertSame($pointsAfter, $this->user->fresh()->points);
        $this->assertSame(1, $this->user->pointTransactions()->where('type', 'activity_credit')->count());
    }

    public function test_wrong_category_is_rejected_and_blurry_image_requires_resubmission(): void
    {
        Queue::fake();
        Http::fake(['*/predict' => Http::sequence()
            ->push(['prediction_label' => 'paper', 'predicted_category' => 'kertas', 'confidence' => .98, 'blur_score' => 140, 'perceptual_hash' => '2222222222222222', 'is_blurry' => false, 'model_version' => 'test'])
            ->push(['prediction_label' => 'unknown', 'predicted_category' => 'lainnya', 'confidence' => 0, 'blur_score' => 3, 'perceptual_hash' => '3333333333333333', 'is_blurry' => true, 'model_version' => 'test'])]);

        $wrongCategory = $this->postJson('/api/activities', $this->payload())->assertCreated()->json('data.id');
        $blurry = $this->postJson('/api/activities', $this->payload([
            'category_id' => 4,
            'photo' => $this->distinctPhoto('blur'),
        ]))->assertCreated()->json('data.id');

        foreach ([$wrongCategory, $blurry] as $id) {
            (new VerifyActivity($id))->handle(app(ActivityVerificationService::class), app(PointService::class));
        }

        $this->assertSame('rejected', Activity::query()->findOrFail($wrongCategory)->status);
        $this->assertSame('resubmit_required', Activity::query()->findOrFail($blurry)->status);
        $this->assertSame(1250, $this->user->fresh()->points);
    }

    public function test_perceptual_duplicate_is_rejected_without_second_credit(): void
    {
        Queue::fake();
        Http::fake(['*/predict' => Http::sequence()
            ->push(['prediction_label' => 'plastic', 'predicted_category' => 'plastik', 'confidence' => .96, 'blur_score' => 130, 'perceptual_hash' => '4444444444444444', 'is_blurry' => false, 'model_version' => 'test'])
            ->push(['prediction_label' => 'plastic', 'predicted_category' => 'plastik', 'confidence' => .96, 'blur_score' => 132, 'perceptual_hash' => '4444444444444444', 'is_blurry' => false, 'model_version' => 'test'])]);

        $firstId = $this->postJson('/api/activities', $this->payload())->assertCreated()->json('data.id');
        $secondId = $this->postJson('/api/activities', $this->payload([
            'photo' => $this->distinctPhoto('near-duplicate'),
        ]))->assertCreated()->json('data.id');
        foreach ([$firstId, $secondId] as $id) {
            (new VerifyActivity($id))->handle(app(ActivityVerificationService::class), app(PointService::class));
        }

        $this->assertSame('approved', Activity::query()->findOrFail($firstId)->status);
        $this->assertSame('rejected', Activity::query()->findOrFail($secondId)->status);
        $this->assertSame(1270, $this->user->fresh()->points);
        $this->assertSame(1, $this->user->pointTransactions()->where('type', 'activity_credit')->count());
    }

    public function test_low_confidence_requires_resubmission_and_grants_no_points(): void
    {
        Queue::fake();
        Http::fake(['*/predict' => Http::response([
            'prediction_label' => 'plastic',
            'predicted_category' => 'plastik',
            'confidence' => .52,
            'blur_score' => 135,
            'perceptual_hash' => '5555555555555555',
            'is_blurry' => false,
            'model_version' => 'test',
        ])]);
        $id = $this->postJson('/api/activities', $this->payload())->assertCreated()->json('data.id');
        (new VerifyActivity($id))->handle(app(ActivityVerificationService::class), app(PointService::class));

        $this->assertSame('resubmit_required', Activity::query()->findOrFail($id)->status);
        $this->assertSame(1250, $this->user->fresh()->points);
    }

    public function test_ml_failure_marks_failed_and_awards_no_points(): void
    {
        Http::fake(['*/predict' => Http::response(['detail' => 'unavailable'], 503)]);
        $this->postJson('/api/activities', $this->payload())->assertCreated();
        $activity = Activity::query()->latest('id')->firstOrFail();
        (new VerifyActivity($activity->id))->handle(app(ActivityVerificationService::class), app(PointService::class));
        $this->assertSame('failed', $activity->fresh()->status);
        $this->assertSame(0, $activity->fresh()->points);
        $this->assertSame(1250, $this->user->fresh()->points);
    }
}
