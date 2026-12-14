import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/core/api/api.dart';
import 'package:go_green/core/storage/session_storage.dart';
import 'package:go_green/screens/forgot_password_screen.dart';
import 'package:go_green/screens/register_screen.dart';
import 'package:go_green/state/state.dart';
import 'package:go_green/theme.dart';
import 'package:go_green/utils/validators.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Validators tambahan', () {
    test('name memvalidasi panjang nama', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Budi Santoso'), isNull);
    });

    test('confirmPassword harus sama dengan password', () {
      expect(Validators.confirmPassword('', '123456'), isNotNull);
      expect(Validators.confirmPassword('123457', '123456'), isNotNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });

    test('weightKg bersifat opsional namun menolak angka tidak valid', () {
      expect(Validators.weightKg(''), isNull);
      expect(Validators.weightKg('abc'), isNotNull);
      expect(Validators.weightKg('0'), isNotNull);
      expect(Validators.weightKg('1.5'), isNull);
      expect(Validators.weightKg('2,5'), isNull);
    });
  });

  group('Session persistence & auth', () {
    test('login dan logout memperbarui SessionStorage', () async {
      final storage = MemorySessionStorage();
      final store = AppStore.seeded(storage: storage);

      expect(await store.restoreSession(), isFalse);

      await store.login(email: 'rawr@gmail.com', password: 'password');
      expect(store.isAuthenticated, isTrue);
      expect(await storage.readLoggedIn(), isTrue);

      final restoredStore = AppStore.seeded(storage: storage);
      expect(await restoredStore.restoreSession(), isTrue);
      expect(restoredStore.user.email, 'rawr@gmail.com');

      await restoredStore.logout();
      expect(restoredStore.isAuthenticated, isFalse);
      expect(await storage.readLoggedIn(), isFalse);
    });

    test('live API login menyimpan token dan mengambil data dashboard',
        () async {
      final storage = MemorySessionStorage();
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
                    'token': 'live-token-99',
                    'user': {
                      'id': 7,
                      'name': 'Rina Hijau',
                      'email': 'rina@example.com',
                      'points': 650,
                      'level': 'Penjaga Bumi',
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
                      'id': 7,
                      'name': 'Rina Hijau',
                      'email': 'rina@example.com',
                      'points': 650,
                      'level': 'Penjaga Bumi',
                    },
                    'stats': {
                      'total_activities': 2,
                      'total_weight_kg': 4,
                      'verified': 2,
                      'pending': 0,
                      'rejected': 0,
                    },
                    'recent_activities': [],
                  },
                }),
                200,
              );
            }
            if (path.endsWith('/activities') ||
                path.endsWith('/rewards') ||
                path.endsWith('/articles') ||
                path.endsWith('/redemptions') ||
                path.endsWith('/notifications')) {
              return http.Response(
                jsonEncode({'success': true, 'data': []}),
                200,
              );
            }
            return http.Response('', 204);
          }),
        ),
      );

      final store = AppStore.seeded(
        api: api,
        storage: storage,
        useLiveApi: true,
      );

      await store.login(email: 'rina@example.com', password: 'password');

      expect(store.token, 'live-token-99');
      expect(store.user.name, 'Rina Hijau');
      expect(store.points, 650);
      expect(await storage.readToken(), 'live-token-99');
    });

    testWidgets('RegisterScreen memvalidasi input dan membuat akun',
        (tester) async {
      final store = AppStore.seeded();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const RegisterScreen(),
          ),
        ),
      );

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Daftar'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(find.text('Email wajib diisi.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Sari Lestari');
      await tester.enterText(find.byType(TextField).at(1), 'sari@example.com');
      await tester.enterText(find.byType(TextField).at(2), 'rahasia1');
      await tester.enterText(find.byType(TextField).at(3), 'rahasia1');

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Daftar'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(store.isAuthenticated, isTrue);
      expect(store.user.name, 'Sari Lestari');
      expect(find.text('SELAMAT DATANG KEMBALI'), findsOneWidget);
    });

    testWidgets('ForgotPasswordScreen memvalidasi email dan mengirim instruksi',
        (tester) async {
      final store = AppStore.seeded();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppStore>.value(
          value: store,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ForgotPasswordScreen(),
          ),
        ),
      );

      await tester.tap(find.text('Kirim Instruksi Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Email wajib diisi.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'sari@example.com');
      await tester.tap(find.text('Kirim Instruksi Reset'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('sari@example.com'),
        findsWidgets,
      );
    });
  });
}
