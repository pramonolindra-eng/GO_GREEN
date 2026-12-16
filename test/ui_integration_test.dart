import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/models/models.dart';
import 'package:go_green/screens/activity_history_screen.dart';
import 'package:go_green/screens/article_screen.dart';
import 'package:go_green/screens/home_screen.dart';
import 'package:go_green/screens/login_screen.dart';
import 'package:go_green/screens/profile_screen.dart';
import 'package:go_green/screens/reward_screen.dart';
import 'package:go_green/state/state.dart';
import 'package:go_green/theme.dart';
import 'package:go_green/widgets/activity_card.dart';
import 'package:go_green/widgets/article_card.dart';
import 'package:go_green/widgets/reward_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() {
    // Test tidak boleh mengambil font dari jaringan.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(AppStore store, Widget child) {
    return ChangeNotifierProvider<AppStore>.value(
      value: store,
      child: MaterialApp(theme: AppTheme.light, home: child),
    );
  }

  testWidgets('riwayat memakai store: jumlah, tab status, dan pencarian',
      (tester) async {
    final store = AppStore.seeded();
    await tester.pumpWidget(wrap(store, const ActivityHistoryScreen()));

    expect(find.text('Total'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Ditolak'));
    await tester.pumpAndSettle();
    expect(find.byType(ActivityCard), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tidakada');
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas tidak ditemukan'), findsOneWidget);
  });

  testWidgets('reward bisa ditukar lewat UI dan saldo berkurang',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final store = AppStore.seeded();
    final before = store.points;
    await tester.pumpWidget(wrap(store, const RewardScreen()));

    final card = find.byType(RewardCard);
    expect(card, findsWidgets);
    await tester.tap(card.first);
    await tester.pumpAndSettle();

    expect(find.text('Detail Reward'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tukar Sekarang')).dy,
      greaterThan(1000),
    );
    await tester.tap(find.text('Tukar Sekarang'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tukar'));
    await tester.pumpAndSettle();

    expect(store.points, before - 500);
    expect(store.redemptions, hasLength(1));
  });

  testWidgets('tombol tukar nonaktif saat poin tidak cukup', (tester) async {
    final store = AppStore(
      user: const User(
        id: '1',
        name: 'Test',
        email: 'test@example.com',
        points: 0,
        level: 'Pemula',
      ),
    );

    await tester.pumpWidget(wrap(store, const RewardScreen()));
    await tester.tap(find.byType(RewardCard).first);
    await tester.pumpAndSettle();

    expect(find.text('Poin Tidak Cukup'), findsOneWidget);
    expect(find.text('Poin kamu kurang 500 untuk tukar reward ini.'),
        findsOneWidget);
  });

  testWidgets('home menampilkan data store dan tombol Lihat Semua',
      (tester) async {
    final store = AppStore.seeded();
    await tester.pumpWidget(wrap(store, const HomeScreen()));

    expect(find.text('SELAMAT DATANG KEMBALI'), findsOneWidget);
    expect(find.text('Fernando Kinansyah'), findsOneWidget);
    expect(find.text('Aktivitas'), findsWidgets);

    await tester.ensureVisible(find.text('Lihat Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat Semua'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Aktivitas'), findsOneWidget);
  });

  testWidgets('artikel mencari lewat store', (tester) async {
    final store = AppStore.seeded();
    await tester.pumpWidget(wrap(store, const ArticleScreen()));

    expect(find.text('Cara Memilah Sampah Rumah Tangga'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kompos');
    await tester.pumpAndSettle();
    expect(find.byType(ArticleCard), findsOneWidget);
    expect(find.text('Manfaat Kompos untuk Tanaman'), findsOneWidget);
  });

  testWidgets('profil memakai data store dan konfirmasi logout',
      (tester) async {
    final store = AppStore.seeded();
    await tester.pumpWidget(wrap(store, const ProfileScreen()));

    expect(find.text('Fernando Kinansyah'), findsOneWidget);
    expect(find.text('rawr@gmail.com'), findsOneWidget);
    expect(find.text('Eco Warrior'), findsOneWidget);

    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari akun?'), findsOneWidget);
  });

  testWidgets('login memakai validator format email dan password',
      (tester) async {
    final store = AppStore.seeded();
    await tester.pumpWidget(wrap(store, const LoginScreen()));

    Future<void> tapMasuk() async {
      await tester.ensureVisible(find.text('Masuk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
    }

    await tapMasuk();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'bukan-email');
    await tester.enterText(find.byType(TextField).at(1), '123');
    await tapMasuk();
    expect(find.text('Format email tidak valid.'), findsOneWidget);
    expect(find.text('Password minimal 6 karakter.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia');
    await tapMasuk();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('SELAMAT DATANG KEMBALI'), findsOneWidget);
  });

  testWidgets('store tetap menjaga stok setelah penukaran', (tester) async {
    final store = AppStore.seeded();
    final reward = store.rewards.firstWhere(
      (r) => r.title == 'Voucher GoPay 20K',
    );
    final stock = reward.stock;

    await tester.pumpWidget(wrap(store, const RewardScreen()));
    await tester.tap(find.byType(RewardCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tukar Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tukar'));
    await tester.pumpAndSettle();

    final updated = store.rewards.firstWhere(
      (r) => r.title == 'Voucher GoPay 20K',
    );
    expect(updated.stock, stock - 1);
    expect(store.redemptions, hasLength(1));
    expect(store.redemptions.first.reward.title, 'Voucher GoPay 20K');
    expect(store.redemptions.first.pointsSpent, 500);
  });

  testWidgets('home aman di layar 360dp dengan textScale 1.3', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore.seeded();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SELAMAT DATANG KEMBALI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grid reward aman di layar 360dp dengan textScale 1.3',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore.seeded();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: const RewardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RewardCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
