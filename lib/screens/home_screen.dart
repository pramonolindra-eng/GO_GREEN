import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/state.dart';
import '../theme.dart';
import '../widgets/activity_card.dart';
import '../widgets/app_icons.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/points_card.dart';
import '../widgets/section_header.dart';
import '../widgets/skeleton_card.dart';
import '../widgets/stat_tile.dart';
import '../utils/store_feedback.dart';
import 'upload_activity_screen.dart';
import 'activity_detail_screen.dart';
import 'activity_history_screen.dart';
import 'reward_screen.dart';
import 'article_screen.dart';
import 'notification_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // IndexedStack menjaga state tampilan (filter/scroll) saat pindah tab.
    final pages = [
      _HomeContent(onSeeAll: () => setState(() => _idx = 1)),
      const ActivityHistoryScreen(),
      const RewardScreen(),
      const ArticleScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _idx, children: pages),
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
  const _HomeContent({required this.onSeeAll});

  final VoidCallback onSeeAll;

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

  // -1 = belum ada kategori dipilih.
  int _category = -1;

  @override
  Widget build(BuildContext context) {
    const pad = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    final store = context.watch<AppStore>();

    final selectedCategory = _category == -1 ? null : _categories[_category];
    final activities = selectedCategory == null
        ? store.recentActivities(3)
        : store.activities
            .where((a) => a.category == selectedCategory)
            .take(3)
            .toList();

    final weight = store.totalWeightKg;
    final weightLabel = weight == weight.roundToDouble()
        ? '${weight.round()}'
        : weight.toStringAsFixed(1);

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => runStoreActionWithFeedback(
          context,
          store,
          store.refreshData,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ContentWidth(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              Padding(padding: pad, child: _header(store)),
              const SizedBox(height: 20),
              Padding(
                padding: pad,
                child: Text(
                  'Bumi lebih baik dimulai dari',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
              Padding(
                padding: pad,
                child: Text(
                  'kebiasaan kecil hari ini.',
                  style: AppText.h1.copyWith(fontSize: 21, height: 1.25),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: pad,
                child: PointsCard(
                  points: store.points,
                  level: store.level,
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
                          value: '${store.totalActivities}',
                          icon: Icons.task_alt_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          label: 'Sampah (kg)',
                          value: weightLabel,
                          icon: Icons.scale_rounded,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: pad,
                child: Text(
                  'Mulai dari hal kecil',
                  style: AppText.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              const Padding(
                padding: pad,
                child: SectionHeader(title: 'Pilah sampahmu'),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilterChipRow(
                labels: _categories,
                icons: [for (final c in _categories) AppIcons.category(c)],
                selectedIndex: _category,
                onSelected: (i) =>
                    setState(() => _category = _category == i ? -1 : i),
              ),
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: pad,
                child: SectionHeader(
                  title: 'Aksi terbarumu',
                  actionLabel: 'Lihat Semua',
                  onAction: widget.onSeeAll,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: pad,
                child: store.isSyncing && activities.isEmpty
                    ? const Column(
                        children: [
                          SkeletonCard(height: 88),
                          SizedBox(height: AppSpacing.md),
                          SkeletonCard(height: 88),
                        ],
                      )
                    : activities.isEmpty
                        ? EmptyState(
                            icon: Icons.eco_rounded,
                            title: selectedCategory == null
                                ? 'Belum ada aktivitas'
                                : 'Belum ada aktivitas $selectedCategory',
                            description: selectedCategory == null
                                ? 'Upload aktivitas pertamamu untuk mulai mengumpulkan poin.'
                                : 'Coba pilih kategori lain atau upload aktivitas baru.',
                            actionLabel: 'Upload Aktivitas',
                            onAction: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UploadActivityScreen(),
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (final a in activities)
                                ActivityCard(
                                  activity: a.toJson(),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ActivityDetailScreen(activity: a),
                                    ),
                                  ),
                                ),
                            ],
                          ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _header(AppStore store) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD9EEDB), Color(0xFFB9DCC2)],
            ),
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
              Text(
                'SELAMAT DATANG KEMBALI',
                style: AppText.caption.copyWith(
                  fontSize: 9,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Text(
                store.user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.h3.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () => _showNotifications(store),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: AppColors.textPrimary,
              ),
              if (store.unreadNotificationCount > 0)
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

  void _showNotifications(AppStore store) {
    final availableRewards = store.rewards.where((r) => r.isAvailable).length;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ContentWidth(
          maxWidth: 480,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Notifikasi', style: AppText.h2)),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationListScreen(),
                          ),
                        );
                      },
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (store.pendingCount == 0 && availableRewards == 0)
                  const EmptyState(
                    icon: Icons.notifications_off_rounded,
                    title: 'Belum ada notifikasi',
                    description: 'Update aktivitas dan reward akan muncul di sini.',
                  )
                else ...[
                  if (store.pendingCount > 0)
                    _NotifTile(
                      icon: Icons.schedule_rounded,
                      title: 'Aktivitas menunggu verifikasi',
                      subtitle:
                          '${store.pendingCount} aktivitas sedang ditinjau (1x24 jam).',
                    ),
                  if (availableRewards > 0)
                    _NotifTile(
                      icon: Icons.card_giftcard_rounded,
                      title: 'Reward tersedia',
                      subtitle:
                          '$availableRewards reward bisa ditukar dengan poinmu.',
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  const _NotifTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.primaryDark),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.label),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
