import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../data/dummy_data.dart';

class RewardDetailScreen extends StatelessWidget {
  final Map<String, dynamic> reward;
  const RewardDetailScreen({super.key, required this.reward});

  @override
  Widget build(BuildContext context) {
    final userPoints = DummyData.userPoints;
    final rewardPoints = reward['points'] as int;
    final canRedeem = userPoints >= rewardPoints;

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
                child: Text(reward['image'],
                    style: const TextStyle(fontSize: 110)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reward['title'],
                      style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          size: 16, color: AppColors.textGrey),
                      const SizedBox(width: 4),
                      Text('Stok: ${reward['stock']}',
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: AppColors.textGrey)),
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
                        Text('${reward['points']} poin',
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
                  Text(reward['description'],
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
                                : 'Poin kamu kurang ${rewardPoints - userPoints} untuk tukar reward ini.',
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
                          ? () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  title: Text('Konfirmasi',
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.bold)),
                                  content: Text(
                                      'Tukar ${reward['points']} poin dengan "${reward['title']}"?',
                                      style: GoogleFonts.poppins()),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Batal'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Reward berhasil ditukar! 🎉'),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                      },
                                      child: const Text('Tukar'),
                                    ),
                                  ],
                                ),
                              );
                            }
                          : null,
                      child: Text(
                          canRedeem ? 'Tukar Sekarang' : 'Poin Tidak Cukup'),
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
}
