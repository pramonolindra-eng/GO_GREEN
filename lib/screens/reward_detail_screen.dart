import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/state.dart';
import '../theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/content_width.dart';
import '../widgets/sticky_action_bar.dart';

class RewardDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reward;
  const RewardDetailScreen({super.key, required this.reward});

  @override
  State<RewardDetailScreen> createState() => _RewardDetailScreenState();
}

class _RewardDetailScreenState extends State<RewardDetailScreen> {
  Map<String, dynamic> get _initial => widget.reward;

  /// Ambil data reward terbaru dari store (stok bisa berubah setelah ditukar).
  Reward _currentReward(AppStore store) {
    final id = '${_initial['id']}';
    for (final r in store.rewards) {
      if (r.id == id) return r;
    }
    return Reward.fromJson(_initial);
  }

  Future<void> _confirm(Reward reward) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.redeem_rounded,
            size: 28,
            color: AppColors.primary,
          ),
        ),
        title: const Text('Konfirmasi', textAlign: TextAlign.center),
        content: Text(
          'Tukar ${reward.points} poin dengan "${reward.title}"?',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Tukar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = await context.read<AppStore>().redeemAsync(reward);
    if (!mounted) return;

    if (result.isSuccess) {
      AppSnackBar.success(
        context,
        'Berhasil menukar "${reward.title}". Sisa ${result.pointsLeft} poin.',
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.fixed,
            backgroundColor: AppColors.dangerDark,
            content: Text(result.message),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final reward = _currentReward(store);

    final userPoints = store.points;
    final outOfStock = !reward.isAvailable;
    final canRedeem = reward.canRedeem(userPoints);
    final shortfall = reward.pointsShortfall(userPoints);

    final String label;
    if (outOfStock) {
      label = 'Stok Habis';
    } else if (!canRedeem) {
      label = 'Poin Tidak Cukup';
    } else {
      label = 'Tukar Sekarang';
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(child: Text('Detail Reward', style: AppText.h1)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cover(reward),
                    ContentWidth(
                      maxWidth: 640,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(reward.title, style: AppText.h1),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  'Stok: ${reward.stock}',
                                  style: AppText.caption.copyWith(fontSize: 13),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _priceCard(reward.points),
                            const SizedBox(height: AppSpacing.xl),
                            Text('Deskripsi', style: AppText.h3),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              reward.description,
                              style: AppText.body.copyWith(height: 1.6),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _affordCard(
                              canRedeem: canRedeem,
                              outOfStock: outOfStock,
                              shortfall: shortfall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            StickyActionBar(
              child: AppButton(
                label: label,
                icon: canRedeem ? Icons.redeem_rounded : null,
                onPressed: canRedeem ? () => _confirm(reward) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cover(Reward reward) {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryContainer, Color(0xFFC8E6C9)],
        ),
      ),
      child: Center(
        child: ExcludeSemantics(
          child: Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              shape: BoxShape.circle,
              boxShadow: AppShadows.card,
            ),
            child: Icon(
              AppIcons.reward(reward.image),
              size: 80,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceCard(int points) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: AppColors.accent, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Harga Poin',
              style: AppText.label.copyWith(color: AppColors.primaryDark),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${AppFormat.number(points)} poin',
                style: AppText.number(size: 22, color: AppColors.primaryDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _affordCard({
    required bool canRedeem,
    required bool outOfStock,
    required int shortfall,
  }) {
    final fg = canRedeem ? AppColors.primaryDark : AppColors.dangerDark;
    final String message;
    if (outOfStock) {
      message = 'Stok reward ini sudah habis. Coba reward lain dulu, ya.';
    } else if (canRedeem) {
      message = 'Poin kamu cukup untuk tukar reward ini!';
    } else {
      message =
          'Poin kamu kurang ${AppFormat.number(shortfall)} untuk tukar reward ini.';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color:
            canRedeem ? AppColors.primaryContainer : AppColors.dangerContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            canRedeem ? Icons.check_circle_rounded : Icons.info_rounded,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AppText.body.copyWith(
                fontSize: 13,
                color: fg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
