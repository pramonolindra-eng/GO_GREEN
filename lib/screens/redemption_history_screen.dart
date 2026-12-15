import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/state.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../utils/store_feedback.dart';

class RedemptionHistoryScreen extends StatelessWidget {
  const RedemptionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.redemptions;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penukaran')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => runStoreActionWithFeedback(
          context,
          store,
          store.refreshData,
        ),
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: AppSpacing.xl),
                  EmptyState(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Belum ada penukaran',
                    description:
                        'Voucher dan reward yang sudah kamu tukar akan muncul di sini.',
                  ),
                ],
              )
            : ContentWidth(
                maxWidth: 720,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: items.length + (store.hasMoreRedemptions ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) {
                    if (i >= items.length) {
                      return Center(
                        child: store.isLoadingMoreRedemptions
                            ? const CircularProgressIndicator()
                            : OutlinedButton(
                                onPressed: () => runStoreActionWithFeedback(
                                  context,
                                  store,
                                  store.loadMoreRedemptions,
                                ),
                                child: const Text('Muat lebih banyak'),
                              ),
                      );
                    }
                    return _RedemptionCard(redemption: items[i]);
                  },
                ),
              ),
      ),
    );
  }
}

class _RedemptionCard extends StatelessWidget {
  const _RedemptionCard({required this.redemption});

  final Redemption redemption;

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d ${months[dt.month - 1]} ${dt.year} • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final code = redemption.code;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(
                  AppIcons.reward(redemption.reward.image),
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(redemption.reward.title, style: AppText.label),
                    const SizedBox(height: 2),
                    Text(
                      _formatDateTime(redemption.createdAt),
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              Text(
                '-${AppFormat.number(redemption.pointsSpent)} PTS',
                style: AppText.number(
                  size: 14,
                  color: AppColors.dangerDark,
                ),
              ),
            ],
          ),
          if (code != null && code.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text('Kode Voucher:', style: AppText.caption),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SelectableText(
                    code,
                    style: AppText.label.copyWith(
                      color: AppColors.primaryDark,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Salin kode',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    AppSnackBar.success(context, 'Kode $code disalin.');
                  },
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
