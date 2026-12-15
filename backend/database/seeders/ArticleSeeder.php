<?php

namespace Database\Seeders;

use App\Models\Article;
use Illuminate\Database\Seeder;

class ArticleSeeder extends Seeder
{
    public function run(): void
    {
        $articles = [
            [
                'title' => 'Cara Memilah Sampah Rumah Tangga',
                'slug' => 'cara-memilah-sampah-rumah-tangga',
                'category' => 'Panduan',
                'read_time_minutes' => 5,
                'image_emoji' => '🗑️',
                'content' => "Memilah sampah adalah langkah pertama untuk hidup ramah lingkungan.\n\n"
                    ."1. Pisahkan sampah organik dan anorganik.\n"
                    ."2. Sampah organik: sisa makanan, daun, sayur.\n"
                    ."3. Sampah anorganik: plastik, kertas, logam, kaca.\n"
                    ."4. Sampah B3 (bahan berbahaya): baterai, lampu, obat.\n\n"
                    .'Dengan memilah sampah, kita membantu proses daur ulang menjadi lebih efisien.',
            ],
            [
                'title' => 'Manfaat Kompos untuk Tanaman',
                'slug' => 'manfaat-kompos-untuk-tanaman',
                'category' => 'Tips',
                'read_time_minutes' => 4,
                'image_emoji' => '🌱',
                'content' => "Kompos adalah pupuk organik hasil penguraian sampah organik.\n\n"
                    ."Manfaat kompos:\n"
                    ."- Menyuburkan tanah\n"
                    ."- Mengurangi sampah TPA\n"
                    ."- Ramah lingkungan\n\n"
                    .'Cara membuat kompos sederhana: siapkan wadah, masukkan sampah organik, aduk tiap 3 hari, dan tunggu 4-6 minggu.',
            ],
            [
                'title' => 'Bahaya Sampah Plastik bagi Laut',
                'slug' => 'bahaya-sampah-plastik-bagi-laut',
                'category' => 'Edukasi',
                'read_time_minutes' => 7,
                'image_emoji' => '🌊',
                'content' => "Setiap tahun, 8 juta ton plastik berakhir di laut.\n\n"
                    ."Dampaknya:\n"
                    ."- Hewan laut mati karena menelan plastik\n"
                    ."- Mikroplastik masuk ke rantai makanan\n"
                    ."- Ekosistem laut rusak\n\n"
                    .'Solusi: kurangi plastik sekali pakai, gunakan tas kain, dan daur ulang.',
            ],
            [
                'title' => '5 Kebiasaan Ramah Lingkungan Sehari-hari',
                'slug' => '5-kebiasaan-ramah-lingkungan-sehari-hari',
                'category' => 'Tips',
                'read_time_minutes' => 3,
                'image_emoji' => '💚',
                'content' => "1. Bawa tumbler sendiri\n"
                    ."2. Gunakan tas kain\n"
                    ."3. Matikan lampu saat tidak dipakai\n"
                    ."4. Hemat air\n"
                    ."5. Pilah sampah\n\n"
                    .'Mulai dari hal kecil, dampaknya besar untuk bumi!',
            ],
        ];

        foreach ($articles as $article) {
            Article::query()->updateOrCreate(
                ['slug' => $article['slug']],
                $article + ['published_at' => now()->subDays(3)],
            );
        }
    }
}
