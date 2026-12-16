import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/content_width.dart';
import '../widgets/status_badge.dart';

class ActivityDetailScreen extends StatelessWidget {
  const ActivityDetailScreen({super.key, required this.activity});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final tint = AppIcons.categoryColor(activity.category);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Aktivitas')),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 640,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _photoCard(tint),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        AppIcons.category(activity.category),
                        color: tint,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activity.category, style: AppText.h2),
                          const SizedBox(height: 2),
                          Text(activity.date, style: AppText.caption),
                        ],
                      ),
                    ),
                    StatusBadge(status: activity.status.value),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _infoCard(),
                if (activity.isRejected ||
                    activity.status == ActivityStatus.resubmitRequired ||
                    activity.status == ActivityStatus.failed) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _rejectionCard(),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text('Deskripsi Kegiatan', style: AppText.h3),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.mdAll,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    activity.description,
                    style: AppText.body.copyWith(height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoCard(Color tint) {
    final bytes = activity.localPhotoBytes;
    final url = activity.photoUrl;
    final isNetworkUrl = url != null &&
        (url.startsWith('http://') || url.startsWith('https://'));

    Widget content;
    if (bytes != null) {
      content = Image.memory(bytes, fit: BoxFit.cover);
    } else if (isNetworkUrl) {
      content = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _photoPlaceholder(tint, url),
      );
    } else {
      content = _photoPlaceholder(tint, url);
    }

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (activity.capturedAt != null || activity.latitude != null)
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .68),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${activity.capturedAt?.toLocal() ?? ''}\n${activity.latitude?.toStringAsFixed(6) ?? '-'}, ${activity.longitude?.toStringAsFixed(6) ?? '-'}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoPlaceholder(Color tint, String? label) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                AppIcons.category(activity.category),
                size: 36,
                color: tint,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              label != null && label.isNotEmpty
                  ? label
                  : 'Foto bukti aktivitas',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard() {
    final pointsText =
        activity.isVerified ? '+${activity.points} poin' : '0 poin';
    final pointsColor = activity.isVerified
        ? AppColors.primaryDark
        : activity.isPending
            ? AppColors.warningText
            : AppColors.textSecondary;

    final weight = activity.weightKg;
    final weightText = weight == null
        ? '-'
        : '${weight == weight.roundToDouble() ? weight.round() : weight.toStringAsFixed(1)} kg';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.isVerified
                      ? 'Poin Diterima'
                      : 'Poin setelah disetujui',
                  style: AppText.caption,
                ),
                const SizedBox(height: 2),
                Text(
                  pointsText,
                  style: AppText.number(size: 20, color: pointsColor),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Berat Sampah', style: AppText.caption),
                const SizedBox(height: 2),
                Text(
                  weightText,
                  style: AppText.number(size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rejectionCard() {
    final reason = activity.rejectionReason?.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.dangerContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.dangerDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alasan Penolakan',
                  style: AppText.label.copyWith(color: AppColors.dangerDark),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  (reason != null && reason.isNotEmpty)
                      ? reason
                      : 'Aktivitas belum memenuhi syarat verifikasi.',
                  style: AppText.body.copyWith(
                    color: AppColors.dangerDark,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
