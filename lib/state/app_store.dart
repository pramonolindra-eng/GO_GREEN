import 'package:flutter/foundation.dart';

import '../core/api/api.dart';
import '../core/storage/session_storage.dart';
import '../data/categories.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import 'redeem_result.dart';

/// Store pusat aplikasi untuk data pengguna, aktivitas, reward, artikel,
/// sesi auth, dan notifikasi.
///
/// Mendukung dua mode:
/// - **Demo/Offline** (`useLiveApi == false`): memakai [SeedData] in-memory +
///   persistensi lokal via [SessionStorage].
/// - **Live API** (`useLiveApi == true`): sinkron dengan Laravel [GoGreenApi].
class AppStore extends ChangeNotifier {
  AppStore({
    User? user,
    List<Activity>? activities,
    List<Reward>? rewards,
    List<Article>? articles,
    List<Redemption>? redemptions,
    List<NotificationItem>? notifications,
    List<ActivityCategory>? categories,
    GoGreenApi? api,
    SessionStorage? storage,
    bool? useLiveApi,
    bool isAuthenticated = false,
  })  : _user = user ?? SeedData.user(),
        _activities = List.of(activities ?? SeedData.activities()),
        _rewards = List.of(rewards ?? SeedData.rewards()),
        _articles = List.of(articles ?? SeedData.articles()),
        _redemptions = List.of(redemptions ?? const []),
        _notifications = List.of(notifications ?? const []),
        _activityCategories = List.of(categories ?? kActivityCategories),
        _api = api,
        _storage = storage ?? MemorySessionStorage(),
        useLiveApi = useLiveApi ?? (api != null && ApiConfig.useLiveApi),
        _isAuthenticated = isAuthenticated {
    _api?.client.setTokenProvider(() => _token);
  }

  /// Store dengan data awal dari [SeedData] (sama dengan DummyData).
  factory AppStore.seeded({
    GoGreenApi? api,
    SessionStorage? storage,
    bool? useLiveApi,
  }) =>
      AppStore(
        api: api,
        storage: storage,
        useLiveApi: useLiveApi,
      );

  final GoGreenApi? _api;
  final SessionStorage _storage;
  final bool useLiveApi;

  User _user;
  final List<Activity> _activities;
  final List<Reward> _rewards;
  final List<Article> _articles;
  final List<Redemption> _redemptions;
  final List<NotificationItem> _notifications;
  List<ActivityCategory> _activityCategories;

  String? _token;
  bool _isAuthenticated;
  bool _isSyncing = false;
  String? _lastError;
  Set<String> _readNotificationIds = {};

  PaginationMeta? _activitiesMeta;
  PaginationMeta? _rewardsMeta;
  PaginationMeta? _articlesMeta;
  PaginationMeta? _redemptionsMeta;

  bool _isLoadingMoreActivities = false;
  bool _isLoadingMoreRewards = false;
  bool _isLoadingMoreArticles = false;
  bool _isLoadingMoreRedemptions = false;

  // ---------------------------------------------------------------- getters

  User get user => _user;
  int get points => _user.points;
  String get level => _user.level;
  bool get isAuthenticated => _isAuthenticated;
  bool get isSyncing => _isSyncing;
  String? get token => _token;

  /// Pesan error terakhir dari sinkronisasi/pagination, untuk feedback UI.
  String? get lastError => _lastError;

  Future<void> loadActivityCategories() async {
    if (!useLiveApi || _api == null) return;
    try {
      final categories = await _api!.fetchActivityCategories();
      if (categories.isNotEmpty) _activityCategories = categories;
    } on ApiException catch (error) {
      _lastError = error.message;
    } catch (_) {
      _lastError = 'Gagal memuat kategori pengajuan.';
    }
    notifyListeners();
  }

  void clearLastError() {
    _lastError = null;
  }

  bool get hasMoreActivities => _activitiesMeta?.hasMore ?? false;
  bool get hasMoreRewards => _rewardsMeta?.hasMore ?? false;
  bool get hasMoreArticles => _articlesMeta?.hasMore ?? false;
  bool get hasMoreRedemptions => _redemptionsMeta?.hasMore ?? false;

  bool get isLoadingMoreActivities => _isLoadingMoreActivities;
  bool get isLoadingMoreRewards => _isLoadingMoreRewards;
  bool get isLoadingMoreArticles => _isLoadingMoreArticles;
  bool get isLoadingMoreRedemptions => _isLoadingMoreRedemptions;

  /// Aktivitas terbaru lebih dulu.
  List<Activity> get activities => List.unmodifiable(_activities);
  List<ActivityCategory> get activityCategories =>
      List.unmodifiable(_activityCategories);

  List<Reward> get rewards => List.unmodifiable(_rewards);

  List<Article> get articles => List.unmodifiable(_articles);

  List<Article> get bookmarkedArticles =>
      List.unmodifiable(_articles.where((a) => a.isBookmarked));

  /// Riwayat penukaran reward, terbaru lebih dulu.
  List<Redemption> get redemptions => List.unmodifiable(_redemptions);

  /// Daftar notifikasi (dari API atau fallback turunan dari state lokal).
  List<NotificationItem> get notifications {
    if (_notifications.isNotEmpty) {
      return List.unmodifiable(_notifications);
    }
    final generated = <NotificationItem>[];
    if (pendingCount > 0) {
      generated.add(
        NotificationItem(
          id: 'local-pending',
          title: 'Aktivitas menunggu verifikasi',
          body: '$pendingCount aktivitas sedang ditinjau (1x24 jam).',
          readAt: _readNotificationIds.contains('local-pending')
              ? DateTime.now()
              : null,
        ),
      );
    }
    final availableRewards = _rewards.where((r) => r.isAvailable).length;
    if (availableRewards > 0) {
      generated.add(
        NotificationItem(
          id: 'local-rewards',
          title: 'Reward tersedia',
          body: '$availableRewards reward bisa ditukar dengan poinmu.',
          readAt: _readNotificationIds.contains('local-rewards')
              ? DateTime.now()
              : null,
        ),
      );
    }
    return List.unmodifiable(generated);
  }

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  int get totalActivities => _user.totalActivities;
  double get totalWeightKg => _user.totalWeightKg;

  int get verifiedCount =>
      _activities.where((a) => a.status == ActivityStatus.approved).length;
  int get pendingCount =>
      _activities.where((a) => a.status == ActivityStatus.processing).length;
  int get resubmitCount => _activities
      .where((a) => a.status == ActivityStatus.resubmitRequired)
      .length;
  int get rejectedCount =>
      _activities.where((a) => a.status == ActivityStatus.rejected).length;
  int get failedCount =>
      _activities.where((a) => a.status == ActivityStatus.failed).length;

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
    if (category == 'Tersimpan') {
      return bookmarkedArticles;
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

  // --------------------------------------------------------- session & auth

  /// Memulihkan sesi tersimpan (token, user, bookmark, status notif).
  /// Mengembalikan `true` jika pengguna siap masuk ke Home.
  Future<bool> restoreSession() async {
    final savedBookmarks = await _storage.readBookmarkedArticleIds();
    _applyBookmarkedIds(savedBookmarks);
    _readNotificationIds = await _storage.readReadNotificationIds();

    final savedToken = await _storage.readToken();
    final savedLoggedIn = await _storage.readLoggedIn();
    final savedUser = await _storage.readUser();

    if (savedUser != null) {
      _user = savedUser;
    }

    if (useLiveApi && _api != null) {
      if (savedToken == null || savedToken.isEmpty) {
        _isAuthenticated = false;
        notifyListeners();
        return false;
      }
      _token = savedToken;
      try {
        _user = await _api!.me();
        _isAuthenticated = true;
        await _storage.writeUser(_user);
        await refreshAll();
        notifyListeners();
        return true;
      } on ApiException catch (e) {
        if (e.isUnauthorized) {
          await _clearLocalAuth();
          notifyListeners();
          return false;
        }
        // Offline / server sementara tidak terjangkau, pakai snapshot user.
        _isAuthenticated = savedUser != null;
        notifyListeners();
        return _isAuthenticated;
      }
    }

    _token = savedToken;
    _isAuthenticated = savedLoggedIn;
    notifyListeners();
    return _isAuthenticated;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (useLiveApi && _api != null) {
      final auth = await _api!.login(email: email, password: password);
      _token = auth.token;
      _user = auth.user;
      _isAuthenticated = true;
      await _persistSession();
      await refreshAll();
      notifyListeners();
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 450));
    final normalizedEmail = email.trim();
    if (_user.email.toLowerCase() != normalizedEmail.toLowerCase() &&
        normalizedEmail.isNotEmpty) {
      // Jika login dengan email baru di mode demo, perbarui email & nama tampil.
      final seed = SeedData.user();
      if (normalizedEmail.toLowerCase() == seed.email.toLowerCase()) {
        _user = seed;
      } else {
        final namePart = normalizedEmail.split('@').first;
        final displayName = namePart.isEmpty
            ? seed.name
            : '${namePart[0].toUpperCase()}${namePart.substring(1)}';
        _user = _user.copyWith(email: normalizedEmail, name: displayName);
      }
    }
    _token = 'demo-session-token';
    _isAuthenticated = true;
    await _persistSession();
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (useLiveApi && _api != null) {
      final auth = await _api!.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _token = auth.token;
      _user = auth.user;
      _isAuthenticated = true;
      await _persistSession();
      await refreshAll();
      notifyListeners();
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 450));
    _user = User(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      points: 0,
      level: levelFor(0),
      totalActivities: 0,
      totalWeightKg: 0,
    );
    _activities.clear();
    _redemptions.clear();
    _token = 'demo-session-token';
    _isAuthenticated = true;
    await _persistSession();
    notifyListeners();
  }

  Future<String> forgotPassword(String email) async {
    if (useLiveApi && _api != null) {
      return _api!.forgotPassword(email);
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return 'Instruksi reset password telah dikirim ke ${email.trim()}.';
  }

  Future<String> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (useLiveApi && _api != null) {
      return _api!.resetPassword(
        email: email,
        token: token,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return 'Password berhasil diperbarui.';
  }

  Future<void> refreshData() async {
    if (useLiveApi && _api != null) {
      await refreshAll();
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    notifyListeners();
  }

  Future<void> logout() async {
    if (useLiveApi && _api != null && _token != null) {
      try {
        await _api!.logout();
      } catch (_) {
        // Tetap lanjut hapus sesi lokal meski network/token gagal.
      }
    }
    await _clearLocalAuth();
    notifyListeners();
  }

  /// Menyegarkan seluruh data dari API.
  ///
  /// Tiap bagian dimuat terpisah supaya satu endpoint yang gagal tidak
  /// membatalkan data lain. Pesan error terakhir tersedia di [lastError].
  Future<void> refreshAll() async {
    if (!useLiveApi || _api == null) return;
    _isSyncing = true;
    _lastError = null;
    notifyListeners();
    try {
      await Future.wait([
        _guard(_loadDashboard),
        _guard(_loadActivities),
        _guard(_loadRewards),
        _guard(_loadArticles),
        _guard(_loadRedemptions),
        _guard(_loadNotifications),
      ]);
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _guard(Future<void> Function() task) async {
    try {
      await task();
    } on ApiException catch (e) {
      _lastError ??= e.message;
    } catch (_) {
      _lastError ??= 'Sebagian data gagal dimuat. Coba lagi.';
    }
  }

  Future<void> _loadDashboard() async {
    final dashboard = await _api!.fetchDashboard();
    _user = dashboard.user;
    await _storage.writeUser(_user);
  }

  Future<void> _loadActivities() async {
    final page = await _api!.fetchActivities();
    _activitiesMeta = page.meta;
    _activities
      ..clear()
      ..addAll(page.items);
  }

  Future<void> _loadRewards() async {
    final page = await _api!.fetchRewards();
    _rewardsMeta = page.meta;
    _rewards
      ..clear()
      ..addAll(page.items);
  }

  Future<void> _loadArticles() async {
    final page = await _api!.fetchArticles();
    _articlesMeta = page.meta;
    _articles
      ..clear()
      ..addAll(page.items);
  }

  Future<void> _loadRedemptions() async {
    final page = await _api!.fetchRedemptions();
    _redemptionsMeta = page.meta;
    _redemptions
      ..clear()
      ..addAll(page.items);
  }

  Future<void> _loadNotifications() async {
    final items = await _api!.fetchNotifications();
    _notifications
      ..clear()
      ..addAll(items);
  }

  Future<void> loadMoreActivities() async {
    if (!useLiveApi ||
        _api == null ||
        _isLoadingMoreActivities ||
        !hasMoreActivities) {
      return;
    }
    _isLoadingMoreActivities = true;
    _lastError = null;
    notifyListeners();
    try {
      final nextPage = (_activitiesMeta?.currentPage ?? 1) + 1;
      final res = await _api!.fetchActivities(page: nextPage);
      _activitiesMeta = res.meta;
      _activities.addAll(res.items);
    } on ApiException catch (e) {
      _lastError = e.message;
    } catch (_) {
      _lastError = 'Gagal memuat aktivitas berikutnya. Coba lagi.';
    } finally {
      _isLoadingMoreActivities = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreRewards() async {
    if (!useLiveApi ||
        _api == null ||
        _isLoadingMoreRewards ||
        !hasMoreRewards) {
      return;
    }
    _isLoadingMoreRewards = true;
    _lastError = null;
    notifyListeners();
    try {
      final nextPage = (_rewardsMeta?.currentPage ?? 1) + 1;
      final res = await _api!.fetchRewards(page: nextPage);
      _rewardsMeta = res.meta;
      _rewards.addAll(res.items);
    } on ApiException catch (e) {
      _lastError = e.message;
    } catch (_) {
      _lastError = 'Gagal memuat reward berikutnya. Coba lagi.';
    } finally {
      _isLoadingMoreRewards = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreArticles() async {
    if (!useLiveApi ||
        _api == null ||
        _isLoadingMoreArticles ||
        !hasMoreArticles) {
      return;
    }
    _isLoadingMoreArticles = true;
    _lastError = null;
    notifyListeners();
    try {
      final nextPage = (_articlesMeta?.currentPage ?? 1) + 1;
      final res = await _api!.fetchArticles(page: nextPage);
      _articlesMeta = res.meta;
      _articles.addAll(res.items);
    } on ApiException catch (e) {
      _lastError = e.message;
    } catch (_) {
      _lastError = 'Gagal memuat artikel berikutnya. Coba lagi.';
    } finally {
      _isLoadingMoreArticles = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreRedemptions() async {
    if (!useLiveApi ||
        _api == null ||
        _isLoadingMoreRedemptions ||
        !hasMoreRedemptions) {
      return;
    }
    _isLoadingMoreRedemptions = true;
    _lastError = null;
    notifyListeners();
    try {
      final nextPage = (_redemptionsMeta?.currentPage ?? 1) + 1;
      final res = await _api!.fetchRedemptions(page: nextPage);
      _redemptionsMeta = res.meta;
      _redemptions.addAll(res.items);
    } on ApiException catch (e) {
      _lastError = e.message;
    } catch (_) {
      _lastError = 'Gagal memuat riwayat berikutnya. Coba lagi.';
    } finally {
      _isLoadingMoreRedemptions = false;
      notifyListeners();
    }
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
    Uint8List? localPhotoBytes,
    double? weightKg,
  }) {
    final cat = categoryByName(category);
    final activity = Activity(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      categoryId: cat.id,
      category: cat.name,
      points: cat.estimatedPoints,
      status: ActivityStatus.pending,
      date: _formatDate(DateTime.now()),
      createdAt: DateTime.now(),
      description: description.trim(),
      icon: cat.icon,
      photoUrl: photoUrl,
      localPhotoBytes: localPhotoBytes,
      weightKg: weightKg,
    );

    _activities.insert(0, activity);
    _user = _user.copyWith(totalActivities: _user.totalActivities + 1);
    notifyListeners();
    return activity;
  }

  /// Pengajuan hanya dapat dibuat melalui API agar server menjadi satu-satunya
  /// pihak yang menetapkan hasil verifikasi dan saldo poin.
  Future<Activity> submitActivity({
    required String category,
    required String description,
    required List<int> photoBytes,
    required String photoName,
    required DateTime capturedAt,
    required double latitude,
    required double longitude,
    required double locationAccuracyM,
    required DateTime locationCapturedAt,
    double? weightKg,
  }) async {
    if (!useLiveApi || _api == null) {
      throw const ApiException(
        message: 'Pengajuan otomatis memerlukan koneksi ke server Go Green.',
        isNetworkError: true,
      );
    }

    final selected = _activityCategories.firstWhere(
      (item) => item.name == category,
      orElse: () =>
          throw const ApiException(message: 'Kategori tidak tersedia.'),
    );
    final created = await _api!.uploadActivity(
      photoBytes: photoBytes,
      filename: photoName,
      categoryId: selected.id,
      description: description,
      capturedAt: capturedAt,
      latitude: latitude,
      longitude: longitude,
      locationAccuracyM: locationAccuracyM,
      locationCapturedAt: locationCapturedAt,
      weightKg: weightKg,
    );
    _activities.insert(0, created);
    _user = _user.copyWith(totalActivities: _user.totalActivities + 1);
    await _storage.writeUser(_user);
    notifyListeners();
    return created;
  }

  /// Menukar [reward] dengan poin pengguna (sinkron/lokal).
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
        code: _generateCode(),
      ),
    );

    notifyListeners();

    return RedeemResult(
      status: RedeemStatus.success,
      pointsLeft: newPoints,
      rewardTitle: current.title,
    );
  }

  /// Menukar [reward] melalui API jika aktif, atau fallback ke [redeem].
  Future<RedeemResult> redeemAsync(Reward reward) async {
    if (!useLiveApi || _api == null) {
      final result = redeem(reward);
      if (result.isSuccess) {
        await _storage.writeUser(_user);
      }
      return result;
    }

    try {
      final res = await _api!.redeemReward(reward.id);
      final index = _rewards.indexWhere((r) => r.id == reward.id);
      if (index != -1) {
        final current = _rewards[index];
        _rewards[index] = current.copyWith(
          stock: current.stock > 0 ? current.stock - 1 : 0,
        );
      }
      _user = _user.copyWith(
        points: res.userPoints,
        level: levelFor(res.userPoints),
      );
      _redemptions.insert(0, res.redemption);
      await _storage.writeUser(_user);
      notifyListeners();
      return RedeemResult(
        status: RedeemStatus.success,
        pointsLeft: res.userPoints,
        rewardTitle: reward.title,
      );
    } on ApiException catch (e) {
      final status = switch (e.statusCode) {
        404 => RedeemStatus.notFound,
        409 when e.message.toLowerCase().contains('stok') =>
          RedeemStatus.outOfStock,
        _ => RedeemStatus.insufficientPoints,
      };
      return RedeemResult(
        status: status,
        pointsLeft: _user.points,
        rewardTitle: reward.title,
      );
    }
  }

  /// Toggle status bookmark artikel & simpan ke penyimpanan lokal / API.
  Future<bool> toggleBookmark(String articleId) async {
    final index = _articles.indexWhere((a) => a.id == articleId);
    if (index == -1) return false;

    final current = _articles[index];
    final nextValue = !current.isBookmarked;
    _articles[index] = current.copyWith(isBookmarked: nextValue);
    notifyListeners();

    final ids = _articles.where((a) => a.isBookmarked).map((a) => a.id).toSet();
    await _storage.writeBookmarkedArticleIds(ids);

    if (useLiveApi && _api != null) {
      try {
        if (nextValue) {
          await _api!.bookmarkArticle(articleId);
        } else {
          await _api!.unbookmarkArticle(articleId);
        }
      } catch (_) {
        // Kembalikan state jika gagal sinkron ke API.
        _articles[index] = current;
        notifyListeners();
        final reverted =
            _articles.where((a) => a.isBookmarked).map((a) => a.id).toSet();
        await _storage.writeBookmarkedArticleIds(reverted);
        rethrow;
      }
    }
    return nextValue;
  }

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    if (useLiveApi && _api != null) {
      _user = await _api!.updateProfile(name: name, email: email);
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      _user = _user.copyWith(name: name.trim(), email: email.trim());
    }
    await _storage.writeUser(_user);
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (useLiveApi && _api != null) {
      await _api!.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  Future<void> markNotificationRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(
        readAt: DateTime.now(),
      );
    }
    _readNotificationIds = {..._readNotificationIds, id};
    notifyListeners();
    await _storage.writeReadNotificationIds(_readNotificationIds);
    if (useLiveApi && _api != null && !id.startsWith('local-')) {
      try {
        await _api!.markNotificationRead(id);
      } catch (_) {}
    }
  }

  Future<void> markAllNotificationsRead() async {
    final now = DateTime.now();
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(readAt: now);
      }
    }
    _readNotificationIds = {
      ..._readNotificationIds,
      for (final n in notifications) n.id,
    };
    notifyListeners();
    await _storage.writeReadNotificationIds(_readNotificationIds);
  }

  // --------------------------------------------------------------- helpers

  Future<void> _persistSession() async {
    await _storage.writeToken(_token);
    await _storage.writeLoggedIn(_isAuthenticated);
    await _storage.writeUser(_user);
  }

  Future<void> _clearLocalAuth() async {
    _token = null;
    _isAuthenticated = false;
    _lastError = null;
    _readNotificationIds = {};
    _notifications.clear();
    for (var i = 0; i < _articles.length; i++) {
      if (_articles[i].isBookmarked) {
        _articles[i] = _articles[i].copyWith(isBookmarked: false);
      }
    }
    await _storage.clearSession();
    await _storage.writeBookmarkedArticleIds({});
    await _storage.writeReadNotificationIds({});
  }

  void _applyBookmarkedIds(Set<String> ids) {
    for (var i = 0; i < _articles.length; i++) {
      final a = _articles[i];
      final shouldBookmark = ids.contains(a.id);
      if (shouldBookmark != a.isBookmarked) {
        _articles[i] = a.copyWith(isBookmarked: shouldBookmark);
      }
    }
  }

  static String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var seed = DateTime.now().microsecondsSinceEpoch;
    final buf = StringBuffer('GG-');
    for (var i = 0; i < 5; i++) {
      buf.write(chars[seed % chars.length]);
      seed ~/= chars.length;
    }
    return buf.toString();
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
