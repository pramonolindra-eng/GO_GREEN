import 'package:flutter/foundation.dart';

import '../data/categories.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import 'redeem_result.dart';

/// Store pusat aplikasi (in-memory) untuk data pengguna, aktivitas, reward,
/// dan artikel.
///
/// Semua perubahan data lewat class ini agar UI cukup `context.watch<AppStore>()`.
/// Saat backend tersambung, implementasi method di sini diganti pemanggilan API
/// tanpa mengubah kontrak untuk UI.
class AppStore extends ChangeNotifier {
  AppStore({
    User? user,
    List<Activity>? activities,
    List<Reward>? rewards,
    List<Article>? articles,
  })  : _user = user ?? SeedData.user(),
        _activities = activities ?? SeedData.activities(),
        _rewards = rewards ?? SeedData.rewards(),
        _articles = articles ?? SeedData.articles();

  /// Store dengan data awal dari [SeedData] (sama dengan DummyData).
  factory AppStore.seeded() => AppStore();

  User _user;
  final List<Activity> _activities;
  final List<Reward> _rewards;
  final List<Article> _articles;
  final List<Redemption> _redemptions = [];

  // ---------------------------------------------------------------- getters

  User get user => _user;
  int get points => _user.points;
  String get level => _user.level;

  /// Aktivitas terbaru lebih dulu.
  List<Activity> get activities => List.unmodifiable(_activities);

  List<Reward> get rewards => List.unmodifiable(_rewards);

  List<Article> get articles => List.unmodifiable(_articles);

  /// Riwayat penukaran reward, terbaru lebih dulu.
  List<Redemption> get redemptions => List.unmodifiable(_redemptions);

  int get totalActivities => _user.totalActivities;
  double get totalWeightKg => _user.totalWeightKg;

  int get verifiedCount => _activities.where((a) => a.isVerified).length;
  int get pendingCount => _activities.where((a) => a.isPending).length;
  int get rejectedCount => _activities.where((a) => a.isRejected).length;

  List<Activity> activitiesByStatus(ActivityStatus? status) {
    if (status == null) return activities;
    return List.unmodifiable(
      _activities.where((a) => a.status == status),
    );
  }

  List<Activity> recentActivities([int limit = 3]) =>
      activities.take(limit).toList();

  /// Filter aktivitas berdasarkan status dan kata kunci.
  List<Activity> filterActivities({
    ActivityStatus? status,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return List.unmodifiable(_activities.where((a) {
      final matchesStatus = status == null || a.status == status;
      final matchesQuery = q.isEmpty ||
          a.category.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }));
  }

  List<Activity> searchActivities(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return activities;
    return List.unmodifiable(_activities.where((a) {
      return a.category.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q);
    }));
  }

  List<Article> articlesByCategory(String? category) {
    if (category == null || category.isEmpty || category == 'Semua') {
      return articles;
    }
    return List.unmodifiable(
      _articles.where((a) => a.category == category),
    );
  }

  List<Article> searchArticles(String query, {String? category}) {
    final q = query.trim().toLowerCase();
    final base = articlesByCategory(category);
    if (q.isEmpty) return base;
    return List.unmodifiable(base.where((a) {
      return a.title.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q) ||
          a.content.toLowerCase().contains(q);
    }));
  }

  // --------------------------------------------------------------- mutations

  /// Menambah aktivitas baru berstatus `pending`.
  ///
  /// Poin belum masuk saldo sampai aktivitas diverifikasi
  /// (lihat [verifyActivity]).
  Activity addActivity({
    required String category,
    required String description,
    String? photoUrl,
    double? weightKg,
  }) {
    final cat = categoryByName(category);
    final activity = Activity(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      category: cat.name,
      points: cat.estimatedPoints,
      status: ActivityStatus.pending,
      date: _formatDate(DateTime.now()),
      createdAt: DateTime.now(),
      description: description.trim(),
      icon: cat.icon,
      photoUrl: photoUrl,
      weightKg: weightKg,
    );

    _activities.insert(0, activity);
    _user = _user.copyWith(totalActivities: _user.totalActivities + 1);
    notifyListeners();
    return activity;
  }

  /// Menandai aktivitas sebagai terverifikasi dan mengkredit poinnya.
  ///
  /// Mengembalikan `false` jika id tidak ditemukan atau status bukan `pending`.
  bool verifyActivity(String id) {
    final index = _activities.indexWhere((a) => a.id == id);
    if (index == -1) return false;

    final activity = _activities[index];
    if (!activity.isPending) return false;

    _activities[index] = activity.copyWith(status: ActivityStatus.verified);

    final newPoints = _user.points + activity.points;
    _user = _user.copyWith(
      points: newPoints,
      level: levelFor(newPoints),
      totalWeightKg: _user.totalWeightKg + (activity.weightKg ?? 0),
    );
    notifyListeners();
    return true;
  }

  /// Menandai aktivitas sebagai ditolak tanpa mengubah poin.
  bool rejectActivity(String id, {String reason = 'Tidak memenuhi syarat'}) {
    final index = _activities.indexWhere((a) => a.id == id);
    if (index == -1) return false;

    final activity = _activities[index];
    if (!activity.isPending) return false;

    _activities[index] = activity.copyWith(
      status: ActivityStatus.rejected,
      rejectionReason: reason,
    );
    notifyListeners();
    return true;
  }

  /// Menukar [reward] dengan poin pengguna.
  ///
  /// Aman dipanggil berulang: poin dan stok dicek langsung dari state
  /// terbaru, sehingga penukaran kedua akan gagal bila poin/stok habis.
  RedeemResult redeem(Reward reward) {
    final index = _rewards.indexWhere((r) => r.id == reward.id);
    if (index == -1) {
      return RedeemResult(
        status: RedeemStatus.notFound,
        pointsLeft: _user.points,
        rewardTitle: reward.title,
      );
    }

    final current = _rewards[index];

    if (!current.isAvailable) {
      return RedeemResult(
        status: RedeemStatus.outOfStock,
        pointsLeft: _user.points,
        rewardTitle: current.title,
      );
    }

    if (_user.points < current.points) {
      return RedeemResult(
        status: RedeemStatus.insufficientPoints,
        pointsLeft: _user.points,
        rewardTitle: current.title,
      );
    }

    _rewards[index] = current.copyWith(stock: current.stock - 1);
    final newPoints = _user.points - current.points;
    _user = _user.copyWith(
      points: newPoints,
      level: levelFor(newPoints),
    );

    _redemptions.insert(
      0,
      Redemption(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        reward: current,
        pointsSpent: current.points,
        createdAt: DateTime.now(),
      ),
    );

    notifyListeners();

    return RedeemResult(
      status: RedeemStatus.success,
      pointsLeft: newPoints,
      rewardTitle: current.title,
    );
  }

  /// Level pengguna berdasarkan total poin.
  static String levelFor(int points) {
    if (points >= 1000) return 'Eco Warrior';
    if (points >= 500) return 'Penjaga Bumi';
    return 'Pemula';
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${months[date.month - 1]} ${date.year}';
  }
}
