import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_card.dart';

class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                    child: _tab('Semua', '${DummyData.activities.length}')),
                Expanded(
                    child: _tab('Verified',
                        '${DummyData.activities.where((e) => e['status'] == 'verified').length}')),
                Expanded(
                    child: _tab('Pending',
                        '${DummyData.activities.where((e) => e['status'] == 'pending').length}')),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: DummyData.activities.length,
              itemBuilder: (_, i) =>
                  ActivityCard(activity: DummyData.activities[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String label, String count) {
    return Column(
      children: [
        Text(count,
            style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary)),
        Text(label,
            style:
                GoogleFonts.poppins(fontSize: 12, color: AppColors.textGrey)),
      ],
    );
  }
}
