import 'package:flutter/material.dart';

import '../theme.dart';

/// Badge status aktivitas: ikon + teks + warna (tidak hanya warna).
/// status: 'verified' | 'pending' | 'rejected'
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  static ({Color bg, Color fg, IconData icon, String label}) _style(
    String status,
  ) {
    switch (status) {
      case 'verified':
        return (
          bg: AppColors.primaryContainer,
          fg: AppColors.primaryDark,
          icon: Icons.check_circle_rounded,
          label: 'Terverifikasi',
        );
      case 'rejected':
        return (
          bg: AppColors.dangerContainer,
          fg: AppColors.dangerDark,
          icon: Icons.cancel_rounded,
          label: 'Ditolak',
        );
      case 'pending':
        return (
          bg: AppColors.accentContainer,
          fg: AppColors.warningText,
          icon: Icons.schedule_rounded,
          label: 'Menunggu',
        );
      default:
        return (
          bg: AppColors.disabled,
          fg: AppColors.textPrimary,
          icon: Icons.help_outline_rounded,
          label: status,
        );
    }
  }

  /// Warna aksen status (untuk garis/ikon di kartu).
  static Color accentFor(String status) => _style(status).fg;

  @override
  Widget build(BuildContext context) {
    final s = _style(status);
    return Semantics(
      label: 'Status: ${s.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(color: s.bg, borderRadius: AppRadius.xlAll),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(s.icon, size: 14, color: s.fg),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                s.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(
                  color: s.fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
