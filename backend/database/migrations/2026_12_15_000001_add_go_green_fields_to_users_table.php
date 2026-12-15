<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->integer('points')->default(0)->after('password');
            $table->string('level', 30)->default('Pemula')->after('points');
            $table->decimal('total_weight_kg', 8, 2)->default(0)->after('level');
            $table->string('avatar_path')->nullable()->after('total_weight_kg');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropColumn(['points', 'level', 'total_weight_kg', 'avatar_path']);
        });
    }
};
