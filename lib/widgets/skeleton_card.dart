import 'package:flutter/material.dart';

import '../theme.dart';

/// Placeholder loading dengan shimmer sederhana (tanpa package).
/// Satu-satunya komponen stateful karena butuh AnimationController.
/// Animasi berhenti otomatis jika pengguna mematikan animasi sistem.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({
    super.key,
    this.height = 96,
    this.width,
    this.borderRadius = AppRadius.lg,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  static const _base = Color(0xFFE6EBE6);
  static const _highlight = Color(0xFFF4F7F4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat konten',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final dx = -1.5 + 3 * _controller.value;
          return Container(
            width: widget.width ?? double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: LinearGradient(
                begin: Alignment(dx - 1, 0),
                end: Alignment(dx + 1, 0),
                colors: const [_base, _highlight, _base],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }
}
