import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/article_card.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  static const _categories = ['Semua', 'Panduan', 'Tips', 'Edukasi'];

  final _search = TextEditingController();
  int _category = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Penyaringan murni tampilan di atas DummyData.
  // TODO(logic): ganti dengan pencarian/filter sungguhan dari sumber data.
  List<Map<String, dynamic>> get _items {
    final q = _search.text.trim().toLowerCase();
    return DummyData.articles.where((a) {
      final catOk = _category == 0 || a['category'] == _categories[_category];
      final qOk = q.isEmpty || (a['title'] as String).toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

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
                            onPressed: () => setState(_search.clear),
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
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Artikel tidak ditemukan',
                      description: 'Coba kata kunci lain atau pilih kategori yang berbeda.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, i) {
                        final a = items[i];
                        return ArticleCard(
                          article: a,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArticleDetailScreen(article: a),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
