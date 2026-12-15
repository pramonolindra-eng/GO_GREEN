<?php

namespace Database\Seeders;

use App\Models\Reward;
use Illuminate\Database\Seeder;

class RewardSeeder extends Seeder
{
    public function run(): void
    {
        $rewards = [
            [
                'title' => 'Voucher GoPay 20K',
                'points_cost' => 500,
                'stock' => 50,
                'image_emoji' => '🎁',
                'description' => 'Voucher saldo GoPay senilai Rp20.000',
            ],
            [
                'title' => 'Tumbler Eco',
                'points_cost' => 800,
                'stock' => 20,
                'image_emoji' => '🥤',
                'description' => 'Tumbler stainless ramah lingkungan 500ml',
            ],
            [
                'title' => 'Tote Bag Kanvas',
                'points_cost' => 400,
                'stock' => 100,
                'image_emoji' => '👜',
                'description' => 'Tote bag kanvas reusable',
            ],
            [
                'title' => 'Pohon Mangga',
                'points_cost' => 300,
                'stock' => 200,
                'image_emoji' => '🌳',
                'description' => 'Donasi 1 bibit pohon mangga',
            ],
            [
                'title' => 'Voucher Alfamart 50K',
                'points_cost' => 1200,
                'stock' => 30,
                'image_emoji' => '🛒',
                'description' => 'Voucher belanja Alfamart Rp50.000',
            ],
            [
                'title' => 'Sedotan Stainless',
                'points_cost' => 250,
                'stock' => 75,
                'image_emoji' => '🥢',
                'description' => 'Set sedotan stainless + pouch',
            ],
        ];

        foreach ($rewards as $reward) {
            Reward::query()->updateOrCreate(
                ['title' => $reward['title']],
                $reward + ['is_active' => true],
            );
        }
    }
}
