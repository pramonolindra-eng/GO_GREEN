import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../state/state.dart';
import '../widgets/activity_card.dart';

class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final activities = store.activities;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(child: _tab('Semua', '${activities.length}')),
                Expanded(child: _tab('Verified', '${store.verifiedCount}')),
                Expanded(child: _tab('Pending', '${store.pendingCount}')),
              ],
            ),
          ),
          Expanded(
            child: activities.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada aktivitas.',
                      style: GoogleFonts.poppins(color: AppColors.textGrey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: activities.length,
                    itemBuilder: (_, i) =>
                        ActivityCard(activity: activities[i].toJson()),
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
