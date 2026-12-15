import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/state.dart';
import '../theme.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/reward_card.dart';
import '../widgets/skeleton_card.dart';
import '../utils/store_feedback.dart';
import 'redemption_history_screen.dart';
import 'reward_detail_screen.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  static const _filters = ['Semua', 'Terjangkau', 'Termurah'];

  int _filter = 0;

  List<Reward> _items(AppStore store) {
    final list = store.rewards.toList();
    if (_filter == 1) {
      return list.where((r) => r.points <= store.points).toList();
    }
    if (_filter == 2) {
      list.sort((a, b) => a.points.compareTo(b.points));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = _items(store);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tukar Poin'),
        actions: [
          IconButton(
            tooltip: 'Riwayat Penukaran',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RedemptionHistoryScreen(),
              ),
            ),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.receipt_long_outlined),
                if (store.redemptions.isNotEmpty)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD5F05B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => runStoreActionWithFeedback(
          context,
          store,
          store.refreshData,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ContentWidth(
            maxWidth: 840,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: _BalanceCard(points: store.points),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilterChipRow(
                  labels: _filters,
                  selectedIndex: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (store.isSyncing && items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Column(
                      children: [
                        SkeletonCard(height: 160),
                        SizedBox(height: AppSpacing.md),
                        SkeletonCard(height: 160),
                      ],
                    ),
                  )
                else if (items.isEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: EmptyState(
                      icon: Icons.card_giftcard_rounded,
                      title: _filter == 1
                          ? 'Belum ada reward terjangkau'
                          : 'Belum ada reward',
                      description: _filter == 1
                          ? 'Kumpulkan poin lagi untuk membuka reward berikutnya.'
                          : 'Reward baru akan muncul di sini.',
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 600 ? 3 : 2;
                        return _grid(items, cols, store.points);
                      },
                    ),
                  ),
                  if (store.hasMoreRewards)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: Center(
                        child: store.isLoadingMoreRewards
                            ? const CircularProgressIndicator()
                            : OutlinedButton(
                                onPressed: () => runStoreActionWithFeedback(
                                  context,
                                  store,
                                  store.loadMoreRewards,
                                ),
                                child: const Text('Muat lebih banyak'),
                              ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Grid 2/3 kolom dengan tinggi kartu mengikuti isi (tanpa aspect ratio tetap),
  /// sehingga aman di 360dp dan textScale 1.3.
  Widget _grid(List<Reward> items, int cols, int userPoints) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += cols) {
      final end = i + cols > items.length ? items.length : i + cols;
      final rowItems = items.sublist(i, end);
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: j < rowItems.length
                        ? RewardCard(
                            reward: rowItems[j].toJson(),
                            userPoints: userPoints,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RewardDetailScreen(
                                  reward: rowItems[j].toJson(),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.lgAll,
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.accentContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.stars_rounded,
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Poin Kamu', style: AppText.caption),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${AppFormat.number(points)} poin',
                      style: AppText.number(size: 24),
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
