import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

class ActivityCard extends StatelessWidget {
  final Map<String, dynamic> activity;
  const ActivityCard({super.key, required this.activity});

  Color _statusColor(String s) {
    switch (s) {
      case 'verified':
        return AppColors.success;
      case 'pending':
        return AppColors.accent;
      default:
        return AppColors.danger;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'verified':
        return 'Terverifikasi';
      case 'pending':
        return 'Menunggu';
      default:
        return 'Ditolak';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child:
                  Text(activity['icon'], style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity['category'],
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(activity['description'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textGrey)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _statusColor(activity['status'])
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _statusLabel(activity['status']),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: _statusColor(activity['status']),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(activity['date'],
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textGrey)),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '+${activity['points']}',
            style: GoogleFonts.poppins(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
