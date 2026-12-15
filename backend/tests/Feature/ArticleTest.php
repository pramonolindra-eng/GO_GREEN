<?php

namespace Tests\Feature;

use App\Models\Article;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ArticleTest extends TestCase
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

    public function test_index_lists_published_articles(): void
    {
        $this->getJson('/api/articles')
            ->assertOk()
            ->assertJsonCount(4, 'data')
            ->assertJsonPath('meta.total', 4)
            ->assertJsonPath('data.0.is_bookmarked', false);
    }

    public function test_articles_can_be_searched_and_filtered(): void
    {
        $this->getJson('/api/articles?search=kompos')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson('/api/articles?category=Panduan')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.category', 'Panduan');
    }

    public function test_article_detail_contains_read_time_label(): void
    {
        $article = Article::query()->where('slug', 'cara-memilah-sampah-rumah-tangga')->firstOrFail();

        $this->getJson('/api/articles/'.$article->id)
            ->assertOk()
            ->assertJsonPath('data.readTime', '5 menit')
            ->assertJsonPath('data.read_time_minutes', 5);
    }

    public function test_bookmark_and_unbookmark_article(): void
    {
        $article = Article::query()->where('slug', 'cara-memilah-sampah-rumah-tangga')->firstOrFail();

        $this->postJson('/api/articles/'.$article->id.'/bookmark')
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertDatabaseHas('bookmarks', [
            'user_id' => $this->user->id,
            'article_id' => $article->id,
        ]);

        $this->getJson('/api/articles/'.$article->id)
            ->assertOk()
            ->assertJsonPath('data.is_bookmarked', true);

        $this->deleteJson('/api/articles/'.$article->id.'/bookmark')
            ->assertOk();

        $this->assertDatabaseMissing('bookmarks', [
            'user_id' => $this->user->id,
            'article_id' => $article->id,
        ]);

        $this->getJson('/api/articles/'.$article->id)
            ->assertOk()
            ->assertJsonPath('data.is_bookmarked', false);
    }
}
