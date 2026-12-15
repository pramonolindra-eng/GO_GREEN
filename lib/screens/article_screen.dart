import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/state.dart';
import '../theme.dart';
import '../widgets/article_card.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/skeleton_card.dart';
import '../utils/store_feedback.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  static const _categories = [
    'Semua',
    'Panduan',
    'Tips',
    'Edukasi',
    'Tersimpan',
  ];

  final _search = TextEditingController();
  int _category = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.searchArticles(
      _search.text,
      category: _categories[_category],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Artikel Go Green')),
      body: ContentWidth(
        maxWidth: 720,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Semantics(
                label: 'Cari artikel',
                textField: true,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  style: AppText.body,
                  decoration: InputDecoration(
                    hintText: 'Cari artikel...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
            ),
            FilterChipRow(
              labels: _categories,
              selectedIndex: _category,
              onSelected: (i) => setState(() => _category = i),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: store.isSyncing && items.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: const [
                        SkeletonCard(height: 100),
                        SizedBox(height: AppSpacing.md),
                        SkeletonCard(height: 100),
                      ],
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => runStoreActionWithFeedback(
                        context,
                        store,
                        store.refreshData,
                      ),
                      child: items.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                const SizedBox(height: AppSpacing.xl),
                                EmptyState(
                                  icon: Icons.search_off_rounded,
                                  title: 'Artikel tidak ditemukan',
                                  description: _search.text.trim().isEmpty
                                      ? 'Belum ada artikel untuk kategori ini.'
                                      : 'Coba kata kunci lain atau pilih kategori yang berbeda.',
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              itemCount: items.length +
                                  (store.hasMoreArticles ? 1 : 0),
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppSpacing.md),
                              itemBuilder: (_, i) {
                                if (i >= items.length) {
                                  return Center(
                                    child: store.isLoadingMoreArticles
                                        ? const CircularProgressIndicator()
                                        : OutlinedButton(
                                            onPressed: () =>
                                                runStoreActionWithFeedback(
                                              context,
                                              store,
                                              store.loadMoreArticles,
                                            ),
                                            child: const Text(
                                              'Muat lebih banyak',
                                            ),
                                          ),
                                  );
                                }
                                final a = items[i];
                                return ArticleCard(
                                  article: a.toJson(),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ArticleDetailScreen(
                                        article: a.toJson(),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
