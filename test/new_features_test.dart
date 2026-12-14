import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/core/storage/session_storage.dart';
import 'package:go_green/screens/activity_detail_screen.dart';
import 'package:go_green/screens/article_detail_screen.dart';
import 'package:go_green/screens/article_screen.dart';
import 'package:go_green/screens/change_password_screen.dart';
import 'package:go_green/screens/edit_profile_screen.dart';
import 'package:go_green/screens/notification_list_screen.dart';
import 'package:go_green/screens/redemption_history_screen.dart';
import 'package:go_green/state/state.dart';
import 'package:go_green/theme.dart';
import 'package:google_fonts/google_fonts.dart';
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

  testWidgets('ActivityDetailScreen menampilkan alasan penolakan jika ditolak',
      (tester) async {
    final store = AppStore.seeded();
    final created = store.addActivity(
      category: 'Plastik',
      description: 'Botol plastik bersih 1 kg',
      weightKg: 1.5,
    );
    store.rejectActivity(created.id, reason: 'Foto terlalu gelap');
    final rejected = store.activities.firstWhere((a) => a.id == created.id);

    await tester.pumpWidget(wrap(store, ActivityDetailScreen(activity: rejected)));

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

  testWidgets('ArticleDetailScreen bookmark tersimpan ke store dan filter Tersimpan',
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
}
