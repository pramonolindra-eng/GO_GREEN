import 'package:flutter/material.dart';

import '../theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  static ({Color bg, Color fg, IconData icon, String label}) _style(
      String status) {
    switch (status) {
      case 'approved':
      case 'verified':
        return (
          bg: AppColors.primaryContainer,
          fg: AppColors.primaryDark,
          icon: Icons.check_circle_rounded,
          label: 'Disetujui'
        );
      case 'rejected':
        return (
          bg: AppColors.dangerContainer,
          fg: AppColors.dangerDark,
          icon: Icons.cancel_rounded,
          label: 'Ditolak'
        );
      case 'processing':
      case 'pending':
        return (
          bg: AppColors.accentContainer,
          fg: AppColors.warningText,
          icon: Icons.hourglass_top_rounded,
          label: 'Diproses'
        );
      case 'resubmit_required':
        return (
          bg: AppColors.accentContainer,
          fg: AppColors.warningText,
          icon: Icons.camera_alt_outlined,
          label: 'Ambil ulang foto'
        );
      case 'failed':
        return (
          bg: AppColors.dangerContainer,
          fg: AppColors.dangerDark,
          icon: Icons.error_outline_rounded,
          label: 'Gagal diproses'
        );
      default:
        return (
          bg: AppColors.disabled,
          fg: AppColors.textPrimary,
          icon: Icons.help_outline_rounded,
          label: status
        );
    }
  }

  static Color accentFor(String status) => _style(status).fg;

  @override
  Widget build(BuildContext context) {
    final style = _style(status);
    return Semantics(
      label: 'Status: ${style.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs),
        decoration:
            BoxDecoration(color: style.bg, borderRadius: AppRadius.xlAll),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: 14, color: style.fg),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
                child: Text(style.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                        color: style.fg, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
