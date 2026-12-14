import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_card.dart';
import '../widgets/app_icons.dart';
import '../widgets/content_width.dart';
import '../widgets/filter_chips.dart';
import '../widgets/points_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';
import 'upload_activity_screen.dart';
import 'activity_history_screen.dart';
import 'reward_screen.dart';
import 'article_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;

  final _pages = const [
    _HomeContent(),
    ActivityHistoryScreen(),
    RewardScreen(),
    ArticleScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      // IndexedStack menjaga state tampilan (filter/scroll) saat pindah tab.
      body: IndexedStack(index: _idx, children: _pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 72,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          shadowColor: const Color(0x331B1F1B),
          elevation: 8,
          indicatorColor: AppColors.primaryContainer,
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((s) {
            final sel = s.contains(WidgetState.selected);
            return AppText.caption.copyWith(
              color: sel ? AppColors.primaryDark : AppColors.textSecondary,
              fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((s) {
            final sel = s.contains(WidgetState.selected);
            return IconThemeData(
              size: 24,
              color: sel ? AppColors.primaryDark : AppColors.textSecondary,
            );
          }),
        ),
        // Label nav dibatasi maks. 1.1x agar 5 tab tetap muat di 360dp.
        child: MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(maxScaleFactor: 1.1),
          ),
          child: NavigationBar(
            selectedIndex: _idx,
            onDestinationSelected: (i) => setState(() => _idx = i),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Aktivitas',
              ),
              NavigationDestination(
                icon: Icon(Icons.card_giftcard_outlined),
                selectedIcon: Icon(Icons.card_giftcard_rounded),
                label: 'Reward',
              ),
              NavigationDestination(
                icon: Icon(Icons.article_outlined),
                selectedIcon: Icon(Icons.article_rounded),
                label: 'Artikel',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  static const _categories = [
    'Plastik',
    'Organik',
    'Kertas',
    'Elektronik',
    'Logam',
  ];

  // -1 = belum ada kategori dipilih. Hanya state visual.
  int _category = -1;

  @override
  Widget build(BuildContext context) {
    const pad = EdgeInsets.symmetric(horizontal: AppSpacing.lg);

    return SafeArea(
      child: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              Padding(padding: pad, child: _header()),
              const SizedBox(height: 20),
              Padding(padding: pad, child: Text('Bumi lebih baik dimulai dari', style: AppText.body.copyWith(color: AppColors.textSecondary))),
              Padding(padding: pad, child: Text('kebiasaan kecil hari ini.', style: AppText.h1.copyWith(fontSize: 21, height: 1.25))),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: pad,
                child: PointsCard(
                  points: DummyData.userPoints,
                  level: DummyData.userLevel,
                  onUpload: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UploadActivityScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: pad,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: StatTile(
                          label: 'Aktivitas',
                          value: '${DummyData.totalActivities}',
                          icon: Icons.task_alt_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          label: 'Sampah (kg)',
                          value: '${DummyData.totalWeightKg}',
                          icon: Icons.scale_rounded,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Padding(padding: pad, child: Text('Mulai dari hal kecil', style: AppText.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700, letterSpacing: .6))),
              const SizedBox(height: 3),
              const Padding(padding: pad, child: SectionHeader(title: 'Pilah sampahmu')), 
              const SizedBox(height: AppSpacing.sm),
              FilterChipRow(
                labels: _categories,
                icons: [for (final c in _categories) AppIcons.category(c)],
                selectedIndex: _category,
                // TODO(logic): terapkan filter kategori pada daftar aktivitas.
                onSelected: (i) =>
                    setState(() => _category = _category == i ? -1 : i),
              ),
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: pad,
                child: SectionHeader(
                  title: 'Aksi terbarumu',
                  actionLabel: 'Lihat Semua',
                  // TODO(logic): pindah ke tab Riwayat (butuh kontrol tab di HomeScreen).
                  onAction: () {},
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: pad,
                child: Column(
                  children: [
                    ...DummyData.activities
                        .take(3)
                        .map((a) => ActivityCard(activity: a)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFD9EEDB), Color(0xFFB9DCC2)]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const ExcludeSemantics(
            child: Icon(
              Icons.person_rounded,
              size: 27,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SELAMAT DATANG KEMBALI', style: AppText.caption.copyWith(fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: AppColors.primary)),
              Text(
                DummyData.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.h3.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifikasi',
          // TODO(logic): buka daftar notifikasi.
          onPressed: () {},
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: AppColors.textPrimary,
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
