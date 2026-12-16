<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('activities', function (Blueprint $table): void {
            $table->string('status', 32)->default('processing')->change();
            $table->timestamp('captured_at')->nullable();
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->decimal('location_accuracy_m', 8, 2)->nullable();
            $table->timestamp('location_captured_at')->nullable();
            $table->char('image_sha256', 64)->nullable()->unique();
            $table->char('perceptual_hash', 16)->nullable()->index();
            $table->foreignId('duplicate_of_activity_id')->nullable()->constrained('activities')->nullOnDelete();
            $table->string('prediction_label', 100)->nullable();
            $table->string('predicted_category', 40)->nullable();
            $table->decimal('prediction_confidence', 6, 5)->nullable();
            $table->decimal('image_blur_score', 12, 4)->nullable();
            $table->string('ml_model_version', 120)->nullable();
        });

        DB::table('activities')->where('status', 'verified')->update(['status' => 'approved']);
        DB::table('activities')->where('status', 'pending')->update(['status' => 'resubmit_required', 'points' => 0, 'rejection_reason' => 'Foto lama tidak memiliki metadata kamera dan lokasi. Silakan ajukan ulang.']);

        Schema::table('point_transactions', function (Blueprint $table): void {
            $table->unique(['user_id', 'type', 'reference_type', 'reference_id'], 'point_transactions_reference_once');
        });
    }

    public function down(): void
    {
        Schema::table('point_transactions', function (Blueprint $table): void {
            $table->dropUnique('point_transactions_reference_once');
        });
        DB::table('activities')->where('status', 'approved')->update(['status' => 'verified']);
        DB::table('activities')->whereIn('status', ['processing', 'resubmit_required', 'failed'])->update(['status' => 'pending']);
        Schema::table('activities', function (Blueprint $table): void {
            $table->dropForeign(['duplicate_of_activity_id']);
            $table->dropUnique(['image_sha256']);
            $table->dropColumn([
                'captured_at', 'latitude', 'longitude', 'location_accuracy_m', 'location_captured_at',
                'image_sha256', 'perceptual_hash', 'duplicate_of_activity_id', 'prediction_label', 'predicted_category',
                'prediction_confidence', 'image_blur_score', 'ml_model_version',
            ]);
            $table->enum('status', ['pending', 'verified', 'rejected'])->default('pending')->change();
        });
    }
};
