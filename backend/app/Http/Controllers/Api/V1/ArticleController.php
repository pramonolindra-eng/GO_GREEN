<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ArticleResource;
use App\Models\Article;
use App\Models\Bookmark;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ArticleController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'category' => ['nullable', 'string', 'max:50'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $userId = $request->user()->id;
        $query = Article::query()
            ->whereNotNull('published_at')
            ->with(['bookmarks' => fn ($bookmarks) => $bookmarks->where('user_id', $userId)])
            ->latest('published_at');

        if (! empty($validated['search'])) {
            $search = $validated['search'];
            $query->where(function ($sub) use ($search): void {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('content', 'like', "%{$search}%");
            });
        }

        if (! empty($validated['category'])) {
            $query->where('category', $validated['category']);
        }

        $paginator = $query->paginate((int) ($validated['per_page'] ?? 20));

        return $this->paginated($paginator, ArticleResource::class, $request);
    }

    public function show(Request $request, Article $article): JsonResponse
    {
        abort_if($article->published_at === null, 404, 'Artikel tidak ditemukan.');

        $article->load([
            'bookmarks' => fn ($bookmarks) => $bookmarks->where('user_id', $request->user()->id),
        ]);

        return $this->success(
            (new ArticleResource($article))->resolve($request),
        );
    }

    public function bookmark(Request $request, Article $article): JsonResponse
    {
        Bookmark::query()->firstOrCreate([
            'user_id' => $request->user()->id,
            'article_id' => $article->id,
        ]);

        return $this->success(null, 'Artikel disimpan.');
    }

    public function unbookmark(Request $request, Article $article): JsonResponse
    {
        Bookmark::query()
            ->where('user_id', $request->user()->id)
            ->where('article_id', $article->id)
            ->delete();

        return $this->success(null, 'Artikel dihapus dari simpanan.');
    }
}
