import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/state.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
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
  // State visual saja.
  // TODO(logic): simpan bookmark ke penyimpanan.
  bool _bookmarked = false;

  Map<String, dynamic> get article => widget.article;

  @override
  Widget build(BuildContext context) {
    final paragraphs = (article['content'] as String).split('\n\n');
    final store = context.watch<AppStore>();
    final currentId = '${article['id']}';
    final others = store.articles
        .where((a) => a.id != currentId)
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
            // TODO(logic): bagikan artikel.
            onPressed: () {},
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: _bookmarked ? 'Hapus dari simpanan' : 'Simpan artikel',
            onPressed: () => setState(() => _bookmarked = !_bookmarked),
            icon: Icon(
              _bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _bookmarked ? AppColors.primary : null,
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
