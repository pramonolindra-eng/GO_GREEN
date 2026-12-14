import 'package:flutter/material.dart';

import '../theme.dart';

/// Kartu poin utama dengan komposisi organik dan aksen ilustratif.
class PointsCard extends StatelessWidget {
  const PointsCard({super.key, required this.points, required this.level, this.onUpload});

  final int points;
  final String level;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF2E8755), Color(0xFF174A35)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadows.points,
      ),
      child: Stack(
        children: [
          Positioned(right: -42, top: -58, child: _orb(190, const Color(0xFFB9E66A).withValues(alpha: .13))),
          Positioned(right: 66, bottom: -78, child: _orb(150, Colors.white.withValues(alpha: .07))),
          Positioned(right: 22, top: 48, child: Transform.rotate(angle: -.55, child: Icon(Icons.eco_rounded, size: 112, color: Colors.white.withValues(alpha: .10)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.spa_rounded, color: Color(0xFFD5F05B), size: 19)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'DOMPET HIJAU',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: Colors.white.withValues(alpha: .82), fontWeight: FontWeight.w700, letterSpacing: 1.3),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .15))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.workspace_premium_rounded, size: 15, color: Color(0xFFD5F05B)),
                      const SizedBox(width: 5),
                      Flexible(child: Text(level, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600))),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 25),
              Text('Total poin terkumpul', style: AppText.body.copyWith(color: Colors.white.withValues(alpha: .82))),
              const SizedBox(height: 2),
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(AppFormat.number(points), style: AppText.number(size: 43, color: Colors.white).copyWith(letterSpacing: -1.5)))),
                const SizedBox(width: 8), Text('PTS', style: AppText.caption.copyWith(color: const Color(0xFFD5F05B), fontWeight: FontWeight.w700, letterSpacing: 1)),
              ]),
              const SizedBox(height: 22),
              if (onUpload != null)
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: onUpload, icon: const Icon(Icons.add_rounded, size: 20), label: const Text('Catat aksi baikmu'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD5F05B), foregroundColor: const Color(0xFF18372A), elevation: 0, padding: const EdgeInsets.symmetric(vertical: 15), textStyle: AppText.label.copyWith(fontWeight: FontWeight.w700), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                )),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
