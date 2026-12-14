import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_card.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  static const _labels = ['Semua', 'Terverifikasi', 'Menunggu', 'Ditolak'];
  static const _statuses = [null, 'verified', 'pending', 'rejected'];

  int _tab = 0;

  int _count(String? status) => status == null
      ? DummyData.activities.length
      : DummyData.activities.where((e) => e['status'] == status).length;

  List<Map<String, dynamic>> get _items {
    final status = _statuses[_tab];
    if (status == null) return DummyData.activities;
    return DummyData.activities.where((e) => e['status'] == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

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
                child: _summary(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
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
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.inbox_rounded,
                    title: 'Belum ada aktivitas',
                    description:
                        'Aktivitas dengan status ini akan muncul di sini.',
                  )
                : ContentWidth(
                    maxWidth: 720,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: items.length,
                      itemBuilder: (_, i) => ActivityCard(activity: items[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    final tiles = [
      _SummaryTile(
        label: 'Total',
        value: _count(null),
        icon: Icons.list_alt_rounded,
        bg: AppColors.background,
        fg: AppColors.textPrimary,
      ),
      _SummaryTile(
        label: 'Terverifikasi',
        value: _count('verified'),
        icon: Icons.check_circle_rounded,
        bg: AppColors.primaryContainer,
        fg: AppColors.primaryDark,
      ),
      _SummaryTile(
        label: 'Menunggu',
        value: _count('pending'),
        icon: Icons.schedule_rounded,
        bg: AppColors.accentContainer,
        fg: AppColors.warningText,
      ),
      _SummaryTile(
        label: 'Ditolak',
        value: _count('rejected'),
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
