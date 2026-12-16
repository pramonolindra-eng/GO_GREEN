<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name' => 'Plastik', 'slug' => 'plastik', 'icon' => '♻️', 'base_points' => 20],
            ['name' => 'Organik', 'slug' => 'organik', 'icon' => '♻️', 'base_points' => 10],
            ['name' => 'Kertas', 'slug' => 'kertas', 'icon' => '♻️', 'base_points' => 15],
            ['name' => 'Elektronik', 'slug' => 'elektronik', 'icon' => '🔋', 'base_points' => 30],
            ['name' => 'Logam', 'slug' => 'logam', 'icon' => '♻️', 'base_points' => 25],
            ['name' => 'Kaca', 'slug' => 'kaca', 'icon' => '♻️', 'base_points' => 20],
            ['name' => 'Lainnya', 'slug' => 'lainnya', 'icon' => '♻️', 'base_points' => 5],
        ];

        foreach ($categories as $category) {
            Category::query()->updateOrCreate(
                ['slug' => $category['slug']],
                $category + ['is_active' => true, 'points_per_kg' => 10],
            );
        }
    }
}
