import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/state.dart';
import '../theme.dart';
import '../widgets/activity_card.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/skeleton_card.dart';
import '../utils/store_feedback.dart';
import 'activity_detail_screen.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  static const _labels = [
    'Semua',
    'Diproses',
    'Disetujui',
    'Ambil ulang',
    'Ditolak',
    'Gagal'
  ];
  static const List<ActivityStatus?> _statuses = [
    null,
    ActivityStatus.processing,
    ActivityStatus.approved,
    ActivityStatus.resubmitRequired,
    ActivityStatus.rejected,
    ActivityStatus.failed,
  ];

  final _search = TextEditingController();
  int _tab = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final status = _statuses[_tab];
    final items = store.filterActivities(status: status, query: _search.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: ContentWidth(
              maxWidth: 720,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _summary(store),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ContentWidth(
            maxWidth: 720,
            child: _searchField(),
          ),
          const SizedBox(height: AppSpacing.sm),
          ContentWidth(
            maxWidth: 720,
            child: FilterChipRow(
              labels: _labels,
              selectedIndex: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: store.isSyncing && items.isEmpty
                ? ContentWidth(
                    maxWidth: 720,
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: const [
                        SkeletonCard(height: 88),
                        SizedBox(height: AppSpacing.md),
                        SkeletonCard(height: 88),
                        SizedBox(height: AppSpacing.md),
                        SkeletonCard(height: 88),
                      ],
                    ),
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
                                icon: _search.text.trim().isEmpty
                                    ? Icons.inbox_rounded
                                    : Icons.search_off_rounded,
                                title: _search.text.trim().isEmpty
                                    ? 'Belum ada aktivitas'
                                    : 'Aktivitas tidak ditemukan',
                                description: _search.text.trim().isEmpty
                                    ? 'Aktivitas dengan status ini akan muncul di sini.'
                                    : 'Coba kata kunci lain atau pilih tab yang berbeda.',
                              ),
                            ],
                          )
                        : ContentWidth(
                            maxWidth: 720,
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              itemCount: items.length +
                                  (store.hasMoreActivities ? 1 : 0),
                              itemBuilder: (_, i) {
                                if (i >= items.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.sm,
                                    ),
                                    child: Center(
                                      child: store.isLoadingMoreActivities
                                          ? const CircularProgressIndicator()
                                          : OutlinedButton(
                                              onPressed: () =>
                                                  runStoreActionWithFeedback(
                                                context,
                                                store,
                                                store.loadMoreActivities,
                                              ),
                                              child: const Text(
                                                'Muat lebih banyak',
                                              ),
                                            ),
                                    ),
                                  );
                                }
                                final item = items[i];
                                return ActivityCard(
                                  activity: item.toJson(),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ActivityDetailScreen(activity: item),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Cari kategori atau deskripsi',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _search.clear();
                    setState(() {});
                  },
                ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.mdAll,
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.mdAll,
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }

  Widget _summary(AppStore store) {
    final tiles = [
      _SummaryTile(
        label: 'Total',
        value: store.activities.length,
        icon: Icons.list_alt_rounded,
        bg: AppColors.background,
        fg: AppColors.textPrimary,
      ),
      _SummaryTile(
        label: 'Terverifikasi',
        value: store.verifiedCount,
        icon: Icons.check_circle_rounded,
        bg: AppColors.primaryContainer,
        fg: AppColors.primaryDark,
      ),
      _SummaryTile(
        label: 'Menunggu',
        value: store.pendingCount,
        icon: Icons.schedule_rounded,
        bg: AppColors.accentContainer,
        fg: AppColors.warningText,
      ),
      _SummaryTile(
        label: 'Ditolak',
        value: store.rejectedCount,
        icon: Icons.cancel_rounded,
        bg: AppColors.dangerContainer,
        fg: AppColors.dangerDark,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final cols = (c.maxWidth >= 520 && scale <= 1.15) ? 4 : 2;
        final w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final t in tiles) SizedBox(width: w, child: t)],
        );
      },
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
        child: Row(
          children: [
            Icon(icon, size: 22, color: fg),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$value', style: AppText.number(size: 20, color: fg)),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
