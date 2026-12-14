import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../models/models.dart';
import '../state/state.dart';
import '../widgets/activity_card.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  ActivityStatus? _filter;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final activities = store.filterActivities(
      status: _filter,
      query: _query,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            color: Colors.white,
            child: Row(
              children: [
                _tab(null, 'Semua', store.activities.length),
                _tab(ActivityStatus.verified, 'Verified', store.verifiedCount),
                _tab(ActivityStatus.pending, 'Pending', store.pendingCount),
                _tab(ActivityStatus.rejected, 'Ditolak', store.rejectedCount),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            color: Colors.white,
            child: TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Cari kategori atau deskripsi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: AppColors.background,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: activities.isEmpty
                ? _emptyState()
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

  Widget _tab(ActivityStatus? status, String label, int count) {
    final selected = _filter == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _filter = status),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text('$count',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                          selected ? AppColors.primary : AppColors.textDark)),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      color:
                          selected ? AppColors.primary : AppColors.textGrey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_toggle_off,
                size: 56, color: AppColors.textGrey.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            Text(
              _query.isNotEmpty
                  ? 'Tidak ada hasil untuk "$_query".'
                  : _filter == null
                      ? 'Belum ada aktivitas.'
                      : 'Belum ada aktivitas ${_filter == ActivityStatus.verified ? 'terverifikasi' : _filter == ActivityStatus.pending ? 'yang menunggu' : 'yang ditolak'}.',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.poppins(fontSize: 14, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
