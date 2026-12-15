import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/core/api/api.dart';
import 'package:go_green/core/storage/session_storage.dart';
import 'package:go_green/models/models.dart';
import 'package:go_green/state/state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _userJson({int points = 777}) => {
      'id': 1,
      'name': 'Fernando',
      'email': 'fernando@example.com',
      'points': points,
      'level': 'Penjaga Bumi',
      'total_activities': 2,
      'total_weight_kg': 3.5,
    };

Map<String, dynamic> _activityJson() => {
      'id': 11,
      'category': 'Plastik',
      'category_id': 1,
      'points': 20,
      'status': 'verified',
      'date': '10 Sep 2026',
      'description': 'Botol plastik',
      'icon': '♻️',
      'weight_kg': 1.5,
    };

Map<String, dynamic> _rewardJson() => {
      'id': 21,
      'title': 'Tumbler Eco',
      'points': 500,
      'stock': 4,
      'description': 'Tumbler ramah lingkungan',
      'image': '🥤',
    };

Map<String, dynamic> _articleJson() => {
      'id': 31,
      'title': 'Cara memilah sampah',
      'category': 'Panduan',
      'readTime': '4 menit',
      'read_time_minutes': 4,
      'image': '📰',
      'content': 'Isi artikel',
      'is_bookmarked': false,
    };

http.Response _success(
  dynamic data, {
  Map<String, dynamic>? meta,
}) {
  return http.Response(
    jsonEncode({
      'success': true,
      'message': 'OK',
      'data': data,
      if (meta != null) 'meta': meta,
    }),
    200,
    headers: {'content-type': 'application/json'},
  );
}

http.Response _serverError() {
  return http.Response(
    jsonEncode({'success': false, 'message': 'Server sedang bermasalah.'}),
    500,
    headers: {'content-type': 'application/json'},
  );
}

Map<String, dynamic> _pageMeta({
  int current = 1,
  int last = 1,
  int total = 1,
}) =>
    {
      'current_page': current,
      'last_page': last,
      'per_page': 20,
      'total': total,
    };

void main() {
  group('AppStore live sync', () {
    test('refreshAll memuat semua data dan poin dari dashboard', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((request) async {
          switch (request.url.path) {
            case '/api/dashboard':
              return _success({
                'user': _userJson(),
                'stats': {
                  'total_activities': 2,
                  'total_weight_kg': 3.5,
                  'verified': 2,
                  'pending': 0,
                  'rejected': 0,
                },
                'recent_activities': [_activityJson()],
              });
            case '/api/activities':
              return _success([_activityJson()], meta: _pageMeta());
            case '/api/rewards':
              return _success([_rewardJson()], meta: _pageMeta());
            case '/api/articles':
              return _success([_articleJson()], meta: _pageMeta());
            case '/api/redemptions':
              return _success([], meta: _pageMeta(total: 0));
            case '/api/notifications':
              return _success([]);
            default:
              return _serverError();
          }
        }),
      );

      final store = AppStore(
        api: GoGreenApi(client),
        storage: MemorySessionStorage(),
        useLiveApi: true,
      );

      await store.refreshAll();

      expect(store.isSyncing, isFalse);
      expect(store.lastError, isNull);
      expect(store.points, 777);
      expect(store.activities, hasLength(1));
      expect(store.rewards.single.title, 'Tumbler Eco');
      expect(store.articles.single.title, 'Cara memilah sampah');
      expect(store.hasMoreActivities, isFalse);
    });

    test('satu endpoint gagal tidak membatalkan data lain', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((request) async {
          switch (request.url.path) {
            case '/api/dashboard':
              return _success({
                'user': _userJson(),
                'stats': const {},
                'recent_activities': const [],
              });
            case '/api/activities':
              return _serverError();
            case '/api/rewards':
              return _success([_rewardJson()], meta: _pageMeta());
            case '/api/articles':
              return _success([_articleJson()], meta: _pageMeta());
            case '/api/redemptions':
              return _success([], meta: _pageMeta(total: 0));
            case '/api/notifications':
              return _success([]);
            default:
              return _serverError();
          }
        }),
      );

      final store = AppStore(
        api: GoGreenApi(client),
        storage: MemorySessionStorage(),
        useLiveApi: true,
      );

      await store.refreshAll();

      expect(store.isSyncing, isFalse);
      expect(store.lastError, 'Server sedang bermasalah.');
      expect(store.points, 777);
      expect(store.rewards, hasLength(1));
      expect(store.articles, hasLength(1));
    });

    test('gagal muat halaman berikutnya tidak melempar exception', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((request) async {
          if (request.url.path == '/api/activities') {
            final page = int.parse(request.url.queryParameters['page'] ?? '1');
            if (page == 1) {
              return _success(
                [_activityJson()],
                meta: _pageMeta(current: 1, last: 2, total: 2),
              );
            }
            return _serverError();
          }
          return _success([], meta: _pageMeta(total: 0));
        }),
      );

      final store = AppStore(
        api: GoGreenApi(client),
        storage: MemorySessionStorage(),
        useLiveApi: true,
      );
      await store.refreshAll();
      expect(store.hasMoreActivities, isTrue);
      final before = store.activities.length;

      await store.loadMoreActivities();

      expect(store.activities, hasLength(before));
      expect(store.lastError, 'Server sedang bermasalah.');
      expect(store.isLoadingMoreActivities, isFalse);
    });
  });

  group('AppStore logout', () {
    test('menghapus sesi, bookmark, dan notifikasi milik akun sebelumnya',
        () async {
      final storage = MemorySessionStorage();
      await storage.writeToken('token-lama');
      await storage.writeLoggedIn(true);
      await storage.writeBookmarkedArticleIds({'31'});
      await storage.writeReadNotificationIds({'notif-1'});

      final store = AppStore(
        user: const User(
          id: '1',
          name: 'Fernando',
          email: 'fernando@example.com',
          points: 777,
          level: 'Penjaga Bumi',
        ),
        activities: const [],
        rewards: const [],
        notifications: const [
          NotificationItem(id: 'notif-1', title: 'Halo', body: 'Pesan'),
        ],
        articles: const [
          Article(
            id: '31',
            title: 'Cara memilah sampah',
            category: 'Panduan',
            readTime: '4 menit',
            image: '📰',
            content: 'Isi artikel',
            isBookmarked: true,
          ),
        ],
        storage: storage,
        useLiveApi: false,
        isAuthenticated: true,
      );
      await store.restoreSession();
      expect(store.isAuthenticated, isTrue);

      await store.logout();

      expect(store.isAuthenticated, isFalse);
      expect(store.token, isNull);
      expect(store.notifications, isEmpty);
      expect(store.articles.single.isBookmarked, isFalse);
      expect(await storage.readToken(), isNull);
      expect(await storage.readLoggedIn(), isFalse);
      expect(await storage.readBookmarkedArticleIds(), isEmpty);
      expect(await storage.readReadNotificationIds(), isEmpty);
    });
  });
}
