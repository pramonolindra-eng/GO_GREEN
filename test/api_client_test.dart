import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/core/api/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient', () {
    test('menyertakan header Accept dan Authorization Bearer saat token ada',
        () async {
      late Map<String, String> capturedHeaders;
      late Uri capturedUri;

      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        tokenProvider: () => 'secret-token',
        httpClient: MockClient((request) async {
          capturedHeaders = request.headers;
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {'status': 'ok'},
            }),
            200,
          );
        }),
      );

      final res = await client.get('/health', query: {'page': 1, 'empty': ''});

      expect(capturedUri.toString(), 'http://example.test/api/health?page=1');
      expect(capturedHeaders['Accept'], 'application/json');
      expect(capturedHeaders['Authorization'], 'Bearer secret-token');
      expect((res.data as Map)['status'], 'ok');
    });

    test('memetakan validation error 422 beserta field errors', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': false,
              'message': 'Data tidak valid.',
              'errors': {
                'email': ['Email wajib diisi.'],
              },
            }),
            422,
          );
        }),
      );

      await expectLater(
        client.post('/auth/login', body: {'email': ''}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.isValidationError, 'isValidationError', isTrue)
              .having((e) => e.firstFieldError('email'), 'email error',
                  'Email wajib diisi.'),
        ),
      );
    });

    test('memetakan 409 conflict dan 204 no content', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/logout')) {
            return http.Response('', 204);
          }
          return http.Response(
            jsonEncode({'success': false, 'message': 'Poin tidak cukup.'}),
            409,
          );
        }),
      );

      final logoutRes = await client.post('/auth/logout');
      expect(logoutRes.data, isNull);

      await expectLater(
        client.post('/rewards/1/redeem'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isConflict, 'isConflict', isTrue)
              .having((e) => e.message, 'message', 'Poin tidak cukup.'),
        ),
      );
    });

    test('memetakan SocketException dan TimeoutException menjadi network error',
        () async {
      final socketClient = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((_) async {
          throw const SocketException('unreachable');
        }),
      );

      await expectLater(
        socketClient.get('/health'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue),
        ),
      );

      final timeoutClient = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((_) async {
          throw TimeoutException('slow');
        }),
      );

      await expectLater(
        timeoutClient.get('/health'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue),
        ),
      );
    });

    test('mem-parse pagination meta dari response list', () async {
      final client = ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [],
              'meta': {
                'current_page': 1,
                'per_page': 20,
                'total': 42,
                'last_page': 3,
              },
            }),
            200,
          );
        }),
      );

      final res = await client.get('/activities');
      expect(res.meta, isNotNull);
      expect(res.meta!.total, 42);
      expect(res.meta!.hasMore, isTrue);
    });
  });

  group('GoGreenApi', () {
    test('login, dashboard, uploadActivity, dan redeemReward', () async {
      final api = GoGreenApi(
        ApiClient(
          baseUrl: 'http://example.test/api',
          httpClient: MockClient((request) async {
            final path = request.url.path;
            if (path.endsWith('/auth/login')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'token': 'tok-123',
                    'user': {
                      'id': 1,
                      'name': 'Fernando Kinansyah',
                      'email': 'rawr@gmail.com',
                      'points': 1250,
                      'level': 'Eco Warrior',
                      'total_activities': 24,
                      'total_weight_kg': 18,
                    },
                  },
                }),
                200,
              );
            }
            if (path.endsWith('/dashboard')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'user': {
                      'id': 1,
                      'name': 'Fernando Kinansyah',
                      'email': 'rawr@gmail.com',
                      'points': 1250,
                      'level': 'Eco Warrior',
                    },
                    'stats': {
                      'total_activities': 24,
                      'total_weight_kg': 18,
                      'verified': 20,
                      'pending': 3,
                      'rejected': 1,
                    },
                    'recent_activities': [],
                  },
                }),
                200,
              );
            }
            if (path.endsWith('/activities') && request.method == 'POST') {
              return http.Response.bytes(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'data': {
                      'id': 99,
                      'category': 'Plastik',
                      'category_id': 1,
                      'points': 20,
                      'status': 'pending',
                      'date': '15 Des 2026',
                      'description': 'Botol plastik bersih',
                      'icon': 'â™»ï¸',
                      'weight_kg': 1.5,
                    },
                  }),
                ),
                201,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }
            if (path.endsWith('/rewards/1/redeem')) {
              return http.Response.bytes(
                utf8.encode(
                  jsonEncode({
                    'success': true,
                    'message': 'Reward berhasil ditukar.',
                    'data': {
                      'user_points': 750,
                      'redemption': {
                        'id': 10,
                        'points_spent': 500,
                        'code': 'GG-8F2K1',
                        'created_at': '2026-12-15T05:00:00+07:00',
                        'reward': {
                          'id': 1,
                          'title': 'Voucher GoPay 20K',
                          'points': 500,
                          'stock': 49,
                          'image': 'ðŸŽ',
                          'description': 'Voucher GoPay',
                        },
                      },
                    },
                  }),
                ),
                201,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final auth = await api.login(email: 'rawr@gmail.com', password: 'secret');
      expect(auth.token, 'tok-123');
      expect(auth.user.name, 'Fernando Kinansyah');

      final dashboard = await api.fetchDashboard();
      expect(dashboard.stats.verified, 20);

      final uploaded = await api.uploadActivity(
        photoBytes: [1, 2, 3],
        filename: 'foto.jpg',
        categoryId: '1',
        description: 'Botol plastik bersih',
        capturedAt: DateTime.utc(2026, 12, 16, 10),
        latitude: -6.2,
        longitude: 106.8,
        locationAccuracyM: 10,
        locationCapturedAt: DateTime.utc(2026, 12, 16, 10),
        weightKg: 1.5,
      );
      expect(uploaded.id, '99');
      expect(uploaded.weightKg, 1.5);

      final redeemed = await api.redeemReward('1');
      expect(redeemed.userPoints, 750);
      expect(redeemed.redemption.code, 'GG-8F2K1');
    });
  });
}
