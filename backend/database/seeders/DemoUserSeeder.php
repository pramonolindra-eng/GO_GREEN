<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\File;

class DemoUserSeeder extends Seeder
{
    private const PLACEHOLDER_PNG = 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAP0lEQVR42mNkYPhfz0AEYBxVSF+FjAwMDP8ZGRn+MzIy/GdgYPhfX18P0jBqAG0VghQyMjAwMDIwMPxnZGT4DwB8bQ0R5wAAAABJRU5ErkJggg==';

    public function run(): void
    {
        /** @var User $user */
        $user = User::query()->updateOrCreate(
            ['email' => 'rawr@gmail.com'],
            [
                'name' => 'Fernando Kinansyah',
                'password' => 'password',
                'points' => 1250,
                'level' => 'Eco Warrior',
                'total_weight_kg' => 18,
                'email_verified_at' => now(),
            ],
        );

        $user->bookmarks()->delete();
        $user->appNotifications()->delete();
        $user->pointTransactions()->delete();
        $user->redemptions()->delete();
        $user->activities()->delete();

        $dir = storage_path('app/public/activities/'.$user->id);
        File::ensureDirectoryExists($dir);
        File::put($dir.'/seed.png', base64_decode(self::PLACEHOLDER_PNG));

        $photoPath = 'activities/'.$user->id.'/seed.png';
        $categories = Category::query()->pluck('id', 'slug');

        $activities = [
            [
                'category_id' => $categories['plastik'],
                'description' => 'Kumpulkan botol plastik di sekitar rumah',
                'weight_kg' => 2.5,
                'points' => 20,
                'status' => 'approved',
                'verified_at' => Carbon::parse('2026-09-10 09:00:00'),
                'created_at' => Carbon::parse('2026-09-10 09:00:00'),
            ],
            [
                'category_id' => $categories['organik'],
                'description' => 'Kompos sampah dapur',
                'weight_kg' => 3,
                'points' => 10,
                'status' => 'approved',
                'verified_at' => Carbon::parse('2026-09-08 10:00:00'),
                'created_at' => Carbon::parse('2026-09-08 10:00:00'),
            ],
            [
                'category_id' => $categories['elektronik'],
                'description' => 'Foto lama perlu dikirim ulang dari kamera aplikasi',
                'weight_kg' => 1.5,
                'points' => 0,
                'status' => 'resubmit_required',
                'created_at' => Carbon::parse('2026-09-07 15:30:00'),
            ],
            [
                'category_id' => $categories['kertas'],
                'description' => 'Kumpulkan kardus bekas',
                'weight_kg' => 4,
                'points' => 15,
                'status' => 'approved',
                'verified_at' => Carbon::parse('2026-09-05 08:15:00'),
                'created_at' => Carbon::parse('2026-09-05 08:15:00'),
            ],
            [
                'category_id' => $categories['plastik'],
                'description' => 'Foto lama perlu dikirim ulang dari kamera aplikasi',
                'weight_kg' => 1.5,
                'points' => 0,
                'status' => 'rejected',
                'rejection_reason' => 'Kategori foto tidak sesuai.',
                'created_at' => Carbon::parse('2026-09-03 17:45:00'),
            ],
        ];

        foreach ($activities as $activity) {
            $user->activities()->create($activity + [
                'photo_path' => $photoPath,
                'updated_at' => $activity['created_at'],
            ]);
        }

        $user->pointTransactions()->create([
            'amount' => 1250,
            'type' => 'adjustment',
            'description' => 'Saldo awal akun demo',
        ]);

        $user->appNotifications()->createMany([
            [
                'title' => 'Aktivitas menunggu verifikasi',
                'body' => '1 aktivitas sedang ditinjau (1x24 jam).',
            ],
            [
                'title' => 'Reward tersedia',
                'body' => '6 reward bisa ditukar dengan poinmu.',
            ],
        ]);
    }
}
