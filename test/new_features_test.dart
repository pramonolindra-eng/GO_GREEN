import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/core/api/api.dart';
import 'package:go_green/core/storage/session_storage.dart';
import 'package:go_green/models/models.dart';
import 'package:go_green/screens/activity_detail_screen.dart';
import 'package:go_green/screens/article_detail_screen.dart';
import 'package:go_green/screens/article_screen.dart';
import 'package:go_green/screens/change_password_screen.dart';
import 'package:go_green/screens/edit_profile_screen.dart';
import 'package:go_green/screens/notification_list_screen.dart';
import 'package:go_green/screens/redemption_history_screen.dart';
import 'package:go_green/screens/reset_password_screen.dart';
import 'package:go_green/screens/upload_activity_screen.dart';
import 'package:go_green/state/state.dart';
import 'package:go_green/theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(AppStore store, Widget child) {
    return ChangeNotifierProvider<AppStore>.value(
      value: store,
      child: MaterialApp(theme: AppTheme.light, home: child),
    );
  }

  testWidgets('UploadActivityScreen hanya menawarkan kamera, tanpa galeri',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester
        .pumpWidget(wrap(AppStore.seeded(), const UploadActivityScreen()));
    await tester.pump();
    expect(find.text('Ambil Foto dengan Kamera'), findsOneWidget);
    expect(find.textContaining('Galeri'), findsNothing);
    expect(find.text('Kirim untuk Analisis Otomatis'), findsOneWidget);
    expect(find.text('Kategori Sampah'), findsOneWidget);
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ajukan Sampah')).dy,
      lessThan(
          tester.getTopLeft(find.text('Kirim untuk Analisis Otomatis')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Kirim untuk Analisis Otomatis')).dy,
      greaterThan(1000),
    );
  });
  testWidgets('ActivityDetailScreen menampilkan alasan penolakan jika ditolak',
      (tester) async {
    final store = AppStore.seeded();
    final created = store.addActivity(
      category: 'Plastik',
      description: 'Botol plastik bersih 1 kg',
      weightKg: 1.5,
    );
    final rejected = created.copyWith(
        status: ActivityStatus.rejected, rejectionReason: 'Foto terlalu gelap');

    await tester
        .pumpWidget(wrap(store, ActivityDetailScreen(activity: rejected)));

    expect(find.text('Detail Aktivitas'), findsOneWidget);
    expect(find.text('Alasan Penolakan'), findsOneWidget);
    expect(find.text('Foto terlalu gelap'), findsOneWidget);
    expect(find.text('1.5 kg'), findsOneWidget);
  });

  testWidgets('RedemptionHistoryScreen menampilkan kode voucher hasil redeem',
      (tester) async {
    final store = AppStore.seeded();
    store.redeem(store.rewards.first);

    await tester.pumpWidget(wrap(store, const RedemptionHistoryScreen()));

    expect(find.text('Riwayat Penukaran'), findsOneWidget);
    expect(find.text('Voucher GoPay 20K'), findsOneWidget);
    expect(find.textContaining('GG-'), findsOneWidget);
  });

  testWidgets(
      'ArticleDetailScreen bookmark tersimpan ke store dan filter Tersimpan',
      (tester) async {
    final storage = MemorySessionStorage();
    final store = AppStore.seeded(storage: storage);
    final article = store.articles.first;

    await tester.pumpWidget(
      wrap(store, ArticleDetailScreen(article: article.toJson())),
    );

    await tester.tap(find.byTooltip('Simpan artikel'));
    await tester.pumpAndSettle();

    expect(store.bookmarkedArticles, hasLength(1));
    expect(await storage.readBookmarkedArticleIds(), contains(article.id));

    await tester.pumpWidget(wrap(store, const ArticleScreen()));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tersimpan'));
    await tester.pumpAndSettle();

    expect(find.text(article.title), findsOneWidget);
  });

  testWidgets('ArticleDetailScreen bagikan menyalin ringkasan ke clipboard',
      (tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final store = AppStore.seeded();
    final article = store.articles.first;

    await tester.pumpWidget(
      wrap(store, ArticleDetailScreen(article: article.toJson())),
    );

    await tester.tap(find.byTooltip('Bagikan'));
    await tester.pumpAndSettle();

    expect(copiedText, contains(article.title));
    expect(find.text('Artikel disalin untuk dibagikan.'), findsOneWidget);
  });

  testWidgets('EditProfileScreen memperbarui nama dan email di AppStore',
      (tester) async {
    final storage = MemorySessionStorage();
    final store = AppStore.seeded(storage: storage);

    await tester.pumpWidget(wrap(store, const EditProfileScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'Andi Pratama');
    await tester.enterText(find.byType(TextField).at(1), 'andi@example.com');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(store.user.name, 'Andi Pratama');
    expect(store.user.email, 'andi@example.com');
    expect((await storage.readUser())?.name, 'Andi Pratama');
  });

  testWidgets('ChangePasswordScreen memvalidasi kecocokan password baru',
      (tester) async {
    final store = AppStore.seeded();

    await tester.pumpWidget(wrap(store, const ChangePasswordScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'lama123');
    await tester.enterText(find.byType(TextField).at(1), 'baru123');
    await tester.enterText(find.byType(TextField).at(2), 'beda123');
    await tester.tap(find.text('Perbarui Password'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi password tidak cocok.'), findsOneWidget);
  });

  testWidgets('NotificationListScreen menandai semua notifikasi dibaca',
      (tester) async {
    final store = AppStore.seeded();
    expect(store.unreadNotificationCount, greaterThan(0));

    await tester.pumpWidget(wrap(store, const NotificationListScreen()));
    await tester.tap(find.text('Tandai dibaca'));
    await tester.pumpAndSettle();

    expect(store.unreadNotificationCount, 0);
  });

  testWidgets('ResetPasswordScreen memvalidasi token dan password baru',
      (tester) async {
    final store = AppStore.seeded();

    await tester.pumpWidget(
      wrap(store, const ResetPasswordScreen(initialEmail: 'user@example.com')),
    );

    await tester.ensureVisible(find.text('Simpan Password Baru'));
    await tester.tap(find.text('Simpan Password Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Kode/token reset wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'TOKEN123');
    await tester.enterText(find.byType(TextField).at(2), 'baru123');
    await tester.enterText(find.byType(TextField).at(3), 'baru123');
    await tester.ensureVisible(find.text('Simpan Password Baru'));
    await tester.tap(find.text('Simpan Password Baru'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Atur Password Baru'), findsNothing);
  });

  test('AppStore pagination loadMoreActivities memuat halaman berikutnya',
      () async {
    final api = GoGreenApi(
      ApiClient(
        baseUrl: 'http://example.test/api',
        httpClient: MockClient((request) async {
          final path = request.url.path;
          final page = request.url.queryParameters['page'] ?? '1';
          if (path.endsWith('/dashboard')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'user': {
                    'id': 1,
                    'name': 'Demo',
                    'email': 'demo@example.com',
                    'points': 100,
                    'level': 'Pemula',
                  },
                  'stats': {
                    'total_activities': 2,
                    'total_weight_kg': 1,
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
          if (path.endsWith('/activities')) {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': page == '1' ? 1 : 2,
                    'category': 'Plastik',
                    'points': 20,
                    'status': 'verified',
                    'date': '15 Des 2026',
                    'description': 'Halaman $page',
                    'icon': 'Ã¢â„¢Â»Ã¯Â¸Â',
                  },
                ],
                'meta': {
                  'current_page': int.parse(page),
                  'per_page': 1,
                  'total': 2,
                  'last_page': 2,
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
          );
        }),
      ),
    );

    final store = AppStore.seeded(api: api, useLiveApi: true);
    await store.refreshAll();
    expect(store.activities, hasLength(1));
    expect(store.hasMoreActivities, isTrue);

    await store.loadMoreActivities();
    expect(store.activities, hasLength(2));
    expect(store.hasMoreActivities, isFalse);
  });
}
