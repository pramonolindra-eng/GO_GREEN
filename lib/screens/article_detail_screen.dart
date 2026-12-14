import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/state.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/article_card.dart';
import '../widgets/content_width.dart';
import '../widgets/section_header.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Map<String, dynamic> article;
  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  Map<String, dynamic> get article => widget.article;

  Article _resolveArticle(AppStore store) {
    final id = '${article['id']}';
    for (final a in store.articles) {
      if (a.id == id) return a;
    }
    return Article.fromJson(article);
  }

  Future<void> _toggleBookmark(Article current) async {
    try {
      final saved = await context.read<AppStore>().toggleBookmark(current.id);
      if (!mounted) return;
      AppSnackBar.success(
        context,
        saved ? 'Artikel disimpan.' : 'Artikel dihapus dari simpanan.',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.fixed,
            backgroundColor: AppColors.dangerDark,
            content: Text('Gagal memperbarui simpanan artikel.'),
          ),
        );
    }
  }

  Future<void> _shareArticle(Article current) async {
    final summary =
        '${current.title} (${current.category} • ${current.readTime})\n\n${current.content}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    AppSnackBar.success(context, 'Artikel disalin untuk dibagikan.');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final current = _resolveArticle(store);
    final paragraphs = current.content.split('\n\n');
    final others = store.articles
        .where((a) => a.id != current.id)
        .take(2)
        .map((a) => a.toJson())
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppText.h2,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        title: const Text('Detail Artikel'),
        actions: [
          IconButton(
            tooltip: 'Bagikan',
            onPressed: () => _shareArticle(current),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip:
                current.isBookmarked ? 'Hapus dari simpanan' : 'Simpan artikel',
            onPressed: () => _toggleBookmark(current),
            icon: Icon(
              current.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: current.isBookmarked ? AppColors.primary : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(),
            ContentWidth(
              maxWidth: 640,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: AppRadius.xlAll,
                          ),
                          child: Text(
                            article['category'] as String,
                            style: AppText.caption.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              article['readTime'] as String,
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(article['title'] as String, style: AppText.h1),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(),
                    const SizedBox(height: AppSpacing.lg),
                    for (final p in paragraphs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: Text(
                          p,
                          style: AppText.body.copyWith(
                            fontSize: 15,
                            height: 1.7,
                          ),
                        ),
                      ),
                    if (others.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      const SectionHeader(title: 'Artikel Lainnya'),
                      const SizedBox(height: AppSpacing.md),
                      for (final a in others)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: ArticleCard(
                            article: a,
                            // Membuka detail artikel lain (layar yang sama).
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ArticleDetailScreen(article: a),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cover() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryContainer, Color(0xFFC8E6C9)],
        ),
      ),
      child: Center(
        child: ExcludeSemantics(
          child: Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              shape: BoxShape.circle,
              boxShadow: AppShadows.card,
            ),
            child: Icon(
              AppIcons.article(article['image'] as String),
              size: 72,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
