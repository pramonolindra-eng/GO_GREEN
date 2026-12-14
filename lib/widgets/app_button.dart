import 'package:flutter/material.dart';

import '../theme.dart';

enum AppButtonVariant { primary, secondary, danger }

/// Tombol standar. Lebar tidak berubah saat [isLoading]:
/// spinner menggantikan ikon, label tetap tampil.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;

  Color get _foreground => switch (variant) {
    AppButtonVariant.primary => Colors.white,
    AppButtonVariant.secondary => AppColors.primary,
    AppButtonVariant.danger => Colors.white,
  };

  @override
  Widget build(BuildContext context) {
    final showLeading = isLoading || icon != null;

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _foreground,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 20),
        if (showLeading) const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    // Saat loading tombol tetap tampil "aktif" (tidak abu-abu) tapi
    // tidak bisa ditekan lagi.
    final VoidCallback? effectiveOnPressed = isLoading ? () {} : onPressed;

    final Widget button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: effectiveOnPressed,
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        child: content,
      ),
      AppButtonVariant.danger => ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dangerDark,
          foregroundColor: Colors.white,
        ),
        child: content,
      ),
    };

    return SizedBox(
      width: expanded ? double.infinity : null,
      child: IgnorePointer(ignoring: isLoading, child: button),
    );
  }
}
