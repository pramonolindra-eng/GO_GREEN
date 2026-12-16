import '../../data/categories.dart';
import '../../models/models.dart';
import 'api_client.dart';

class AuthPayload {
  const AuthPayload({required this.token, required this.user});

  final String token;
  final User user;
}

class DashboardStats {
  const DashboardStats({
    required this.totalActivities,
    required this.totalWeightKg,
    required this.verified,
    required this.pending,
    required this.rejected,
  });

  final int totalActivities;
  final double totalWeightKg;
  final int verified;
  final int pending;
  final int rejected;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalActivities: (json['total_activities'] as num?)?.toInt() ?? 0,
      totalWeightKg: (json['total_weight_kg'] as num?)?.toDouble() ?? 0,
      verified: (json['verified'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      rejected: (json['rejected'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardPayload {
  const DashboardPayload({
    required this.user,
    required this.stats,
    required this.recentActivities,
  });

  final User user;
  final DashboardStats stats;
  final List<Activity> recentActivities;
}

class RedeemApiResult {
  const RedeemApiResult({
    required this.redemption,
    required this.userPoints,
    this.message,
  });

  final Redemption redemption;
  final int userPoints;
  final String? message;
}

class PaginatedList<T> {
  const PaginatedList({required this.items, this.meta});

  final List<T> items;
  final PaginationMeta? meta;
}

/// Service endpoint Go Green API v1 sesuai `docs/backend/api-contract.md`.
class GoGreenApi {
  GoGreenApi(this.client);

  final ApiClient client;

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  User _extractUser(dynamic data) {
    final map = _asMap(data);
    final inner = map['user'];
    if (inner is Map) {
      return User.fromJson(Map<String, dynamic>.from(inner));
    }
    return User.fromJson(map);
  }

  // ------------------------------------------------------------------ health

  Future<bool> healthCheck() async {
    final res = await client.get('/health');
    final map = _asMap(res.data);
    return map['status'] == 'ok';
  }

  // -------------------------------------------------------------------- auth

  Future<AuthPayload> login({
    required String email,
    required String password,
  }) async {
    final res = await client.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    final map = _asMap(res.data);
    return AuthPayload(
      token: map['token'] as String? ?? '',
      user: _extractUser(map),
    );
  }

  Future<AuthPayload> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await client.post(
      '/auth/register',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    final map = _asMap(res.data);
    return AuthPayload(
      token: map['token'] as String? ?? '',
      user: _extractUser(map),
    );
  }

  Future<User> me() async {
    final res = await client.get('/auth/me');
    return _extractUser(res.data);
  }

  Future<void> logout() async {
    await client.post('/auth/logout');
  }

  Future<String> forgotPassword(String email) async {
    final res = await client.post(
      '/auth/forgot-password',
      body: {'email': email.trim()},
    );
    final map = _asMap(res.data);
    return (map['message'] as String?) ??
        res.message ??
        'Instruksi reset password telah dikirim ke email kamu.';
  }

  Future<String> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await client.post(
      '/auth/reset-password',
      body: {
        'email': email.trim(),
        'token': token.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    final map = _asMap(res.data);
    return (map['message'] as String?) ??
        res.message ??
        'Password berhasil diperbarui.';
  }

  // --------------------------------------------------------------- dashboard

  Future<DashboardPayload> fetchDashboard() async {
    final res = await client.get('/dashboard');
    final map = _asMap(res.data);
    return DashboardPayload(
      user: User.fromJson(_asMap(map['user'])),
      stats: DashboardStats.fromJson(_asMap(map['stats'])),
      recentActivities:
          _asList(map['recent_activities']).map(Activity.fromJson).toList(),
    );
  }

  // -------------------------------------------------------------- activities

  Future<List<ActivityCategory>> fetchActivityCategories() async {
    final response = await client.get('/categories');
    return _asList(response.data).map(ActivityCategory.fromJson).toList();
  }

  Future<PaginatedList<Activity>> fetchActivities({
    ActivityStatus? status,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await client.get(
      '/activities',
      query: {
        if (status != null) 'status': status.value,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'page': page,
        'per_page': perPage,
      },
    );
    return PaginatedList(
      items: _asList(response.data).map(Activity.fromJson).toList(),
      meta: response.meta,
    );
  }

  Future<Activity> uploadActivity({
    required List<int> photoBytes,
    required String filename,
    required String categoryId,
    required String description,
    required DateTime capturedAt,
    required double latitude,
    required double longitude,
    required double locationAccuracyM,
    required DateTime locationCapturedAt,
    double? weightKg,
  }) async {
    final response = await client.postMultipart(
      '/activities',
      fields: {
        'category_id': categoryId,
        'description': description.trim(),
        'captured_at': capturedAt.toUtc().toIso8601String(),
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'location_accuracy_m': locationAccuracyM.toString(),
        'location_captured_at': locationCapturedAt.toUtc().toIso8601String(),
        if (weightKg != null) 'weight_kg': weightKg.toString(),
      },
      fileField: 'photo',
      fileBytes: photoBytes,
      filename: filename,
    );
    return Activity.fromJson(_asMap(response.data));
  }

  Future<Activity> fetchActivity(String id) async {
    final response = await client.get('/activities/$id');
    return Activity.fromJson(_asMap(response.data));
  }
  // ----------------------------------------------------------------- rewards

  Future<PaginatedList<Reward>> fetchRewards({
    String? search,
    String? filter,
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await client.get(
      '/rewards',
      query: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (filter != null && filter.isNotEmpty) 'filter': filter,
        'page': page,
        'per_page': perPage,
      },
    );
    return PaginatedList(
      items: _asList(res.data).map(Reward.fromJson).toList(),
      meta: res.meta,
    );
  }

  Future<Reward> fetchReward(String id) async {
    final res = await client.get('/rewards/$id');
    return Reward.fromJson(_asMap(res.data));
  }

  Future<RedeemApiResult> redeemReward(String id) async {
    final res = await client.post('/rewards/$id/redeem');
    final map = _asMap(res.data);
    return RedeemApiResult(
      redemption: Redemption.fromJson(_asMap(map['redemption'])),
      userPoints: (map['user_points'] as num?)?.toInt() ?? 0,
      message: res.message,
    );
  }

  Future<PaginatedList<Redemption>> fetchRedemptions({
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await client.get(
      '/redemptions',
      query: {'page': page, 'per_page': perPage},
    );
    return PaginatedList(
      items: _asList(res.data).map(Redemption.fromJson).toList(),
      meta: res.meta,
    );
  }

  // ---------------------------------------------------------------- articles

  Future<PaginatedList<Article>> fetchArticles({
    String? search,
    String? category,
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await client.get(
      '/articles',
      query: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != null && category.isNotEmpty && category != 'Semua')
          'category': category,
        'page': page,
        'per_page': perPage,
      },
    );
    return PaginatedList(
      items: _asList(res.data).map(Article.fromJson).toList(),
      meta: res.meta,
    );
  }

  Future<Article> fetchArticle(String id) async {
    final res = await client.get('/articles/$id');
    return Article.fromJson(_asMap(res.data));
  }

  Future<void> bookmarkArticle(String id) async {
    await client.post('/articles/$id/bookmark');
  }

  Future<void> unbookmarkArticle(String id) async {
    await client.delete('/articles/$id/bookmark');
  }

  // --------------------------------------------------- profile & notif

  Future<User> updateProfile({
    required String name,
    required String email,
  }) async {
    final res = await client.patch(
      '/profile',
      body: {'name': name.trim(), 'email': email.trim()},
    );
    return _extractUser(res.data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await client.patch(
      '/profile/password',
      body: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<List<NotificationItem>> fetchNotifications() async {
    final res = await client.get('/notifications');
    return _asList(res.data).map(NotificationItem.fromJson).toList();
  }

  Future<void> markNotificationRead(String id) async {
    await client.patch('/notifications/$id/read');
  }
}
