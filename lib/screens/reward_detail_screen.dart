import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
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
  bool _isLoading = false;

  Map<String, dynamic> get reward => widget.reward;

  Future<void> _confirm() async {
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
          'Tukar ${reward['points']} poin dengan "${reward['title']}"?',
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

    setState(() => _isLoading = true);
    // TODO(logic): proses penukaran ke server; delay ini hanya simulasi loading.
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);
    AppSnackBar.success(context, 'Reward berhasil ditukar!');
  }

  @override
  Widget build(BuildContext context) {
    final userPoints = DummyData.userPoints;
    final rewardPoints = reward['points'] as int;
    final canRedeem = userPoints >= rewardPoints;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Reward')),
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
                    Text(reward['title'] as String, style: AppText.h1),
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
                          'Stok: ${reward['stock']}',
                          style: AppText.caption.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _priceCard(rewardPoints),
                    const SizedBox(height: AppSpacing.xl),
                    Text('Deskripsi', style: AppText.h3),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      reward['description'] as String,
                      style: AppText.body.copyWith(height: 1.6),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _affordCard(canRedeem, rewardPoints - userPoints),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: StickyActionBar(
        child: AppButton(
          label: canRedeem ? 'Tukar Sekarang' : 'Poin Tidak Cukup',
          icon: canRedeem ? Icons.redeem_rounded : null,
          isLoading: _isLoading,
          onPressed: canRedeem ? _confirm : null,
        ),
      ),
    );
  }

  Widget _cover() {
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
              AppIcons.reward(reward['image'] as String),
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

  Widget _affordCard(bool canRedeem, int deficit) {
    final fg = canRedeem ? AppColors.primaryDark : AppColors.dangerDark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: canRedeem
            ? AppColors.primaryContainer
            : AppColors.dangerContainer,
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
              canRedeem
                  ? 'Poin kamu cukup untuk tukar reward ini!'
                  : 'Poin kamu kurang $deficit untuk tukar reward ini.',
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
