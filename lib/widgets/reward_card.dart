import 'package:flutter/material.dart';

import '../theme.dart';
import 'app_icons.dart';

/// Kartu reward untuk grid. Tinggi mengikuti isi (aman di textScale besar);
/// samakan tinggi antar-kartu dengan IntrinsicHeight di layar pemanggil.
class RewardCard extends StatelessWidget {
  const RewardCard({
    super.key,
    required this.reward,
    required this.userPoints,
    this.onTap,
  });

  final Map<String, dynamic> reward;
  final int userPoints;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final points = reward['points'] as int;
    final stock = reward['stock'] as int;
    final enough = userPoints >= points;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 88,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryContainer, Color(0xFFD3EBD5)],
                    ),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: ExcludeSemantics(
                    child: Icon(
                      AppIcons.reward(reward['image'] as String),
                      size: 44,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  reward['title'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label,
                ),
                const Spacer(),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        AppFormat.number(points),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.number(
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('poin', style: AppText.caption),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _AffordPill(enough: enough, deficit: points - userPoints),
                    Text(
                      stock > 0 ? 'Stok $stock' : 'Stok habis',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AffordPill extends StatelessWidget {
  const _AffordPill({required this.enough, required this.deficit});

  final bool enough;
  final int deficit;

  @override
  Widget build(BuildContext context) {
    final bg = enough ? AppColors.primaryContainer : AppColors.accentContainer;
    final fg = enough ? AppColors.primaryDark : AppColors.warningText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.xlAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            enough ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              enough ? 'Poin cukup' : 'Kurang ${AppFormat.number(deficit)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
