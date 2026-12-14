import 'package:flutter/material.dart';

import '../theme.dart';
import 'content_width.dart';

/// Bar aksi yang menempel di bawah layar (pakai di Scaffold.bottomNavigationBar).
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F1B1F1B),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ContentWidth(maxWidth: 600, child: child),
        ),
      ),
    );
  }
}
