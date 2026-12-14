import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/reward_card.dart';
import 'reward_detail_screen.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  static const _filters = ['Semua', 'Terjangkau', 'Termurah'];

  int _filter = 0;

  List<Map<String, dynamic>> get _items {
    var list = List<Map<String, dynamic>>.of(DummyData.rewards);
    if (_filter == 1) {
      list = list
          .where((r) => (r['points'] as int) <= DummyData.userPoints)
          .toList();
    } else if (_filter == 2) {
      list.sort((a, b) => (a['points'] as int).compareTo(b['points'] as int));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      appBar: AppBar(title: const Text('Tukar Poin')),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 840,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _BalanceCard(),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilterChipRow(
                labels: _filters,
                selectedIndex: _filter,
                onSelected: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: EmptyState(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Belum ada reward',
                    description: 'Reward yang terjangkau akan muncul saat poinmu bertambah.',
                  ),
                )
              else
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
                      return _grid(items, cols);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Grid 2/3 kolom dengan tinggi kartu mengikuti isi (tanpa aspect ratio tetap),
  /// sehingga aman di 360dp dan textScale 1.3.
  Widget _grid(List<Map<String, dynamic>> items, int cols) {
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
                            reward: rowItems[j],
                            userPoints: DummyData.userPoints,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RewardDetailScreen(reward: rowItems[j]),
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
  const _BalanceCard();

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
                      '${AppFormat.number(DummyData.userPoints)} poin',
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
