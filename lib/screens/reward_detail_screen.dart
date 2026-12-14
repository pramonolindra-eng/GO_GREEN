import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/models.dart';
import '../state/state.dart';

class RewardDetailScreen extends StatelessWidget {
  final Map<String, dynamic> reward;
  const RewardDetailScreen({super.key, required this.reward});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final rewardId = '${reward['id']}';

    // Ambil versi terbaru dari store supaya stok/poin ikut berubah
    // setelah penukaran tanpa perlu menutup layar.
    final current = store.rewards.firstWhere(
      (r) => r.id == rewardId,
      orElse: () => Reward.fromJson(reward),
    );

    final userPoints = store.points;
    final canRedeem = current.canRedeem(userPoints);
    final shortfall = current.pointsShortfall(userPoints);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Reward')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 220,
              color: AppColors.primaryLight.withValues(alpha: 0.2),
              child: Center(
                child:
                    Text(current.image, style: const TextStyle(fontSize: 110)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(current.title,
                      style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          size: 16, color: AppColors.textGrey),
                      const SizedBox(width: 4),
                      Text(
                          current.stock > 0
                              ? 'Stok: ${current.stock}'
                              : 'Stok habis',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: current.stock > 0
                                  ? AppColors.textGrey
                                  : AppColors.danger)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Harga Poin',
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                        Text('${current.points} poin',
                            style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Deskripsi',
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(current.description,
                      style: GoogleFonts.poppins(fontSize: 14, height: 1.6)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: canRedeem
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          canRedeem
                              ? Icons.check_circle_outline
                              : Icons.info_outline,
                          color:
                              canRedeem ? AppColors.success : AppColors.danger,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            canRedeem
                                ? 'Poin kamu cukup untuk tukar reward ini!'
                                : current.stock <= 0
                                    ? 'Stok reward sedang habis.'
                                    : 'Poin kamu kurang $shortfall untuk tukar reward ini.',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canRedeem
                          ? () => _confirmRedeem(context, current)
                          : null,
                      child: Text(canRedeem
                          ? 'Tukar Sekarang'
                          : current.stock <= 0
                              ? 'Stok Habis'
                              : 'Poin Tidak Cukup'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRedeem(BuildContext context, Reward current) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Konfirmasi',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Tukar ${current.points} poin dengan "${current.title}"?',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              final result = context.read<AppStore>().redeem(current);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result.message),
                  backgroundColor:
                      result.isSuccess ? AppColors.success : AppColors.danger,
                ),
              );
            },
            child: const Text('Tukar'),
          ),
        ],
      ),
    );
  }
}
