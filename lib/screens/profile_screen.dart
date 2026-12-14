import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/state.dart';
import '../theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_icons.dart';
import '../widgets/content_width.dart';
import '../widgets/stat_tile.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'notification_list_screen.dart';
import 'redemption_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
  }

  void _showHelpSheet(BuildContext context) {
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
                Text('Pusat Bantuan', style: AppText.h2),
                const SizedBox(height: AppSpacing.md),
                const _HelpTile(
                  icon: Icons.add_a_photo_outlined,
                  title: 'Cara Mengumpulkan Poin',
                  body:
                      'Upload foto bukti pemilahan sampah dari tombol "Catat aksi baikmu". Poin masuk setelah diverifikasi dalam 1x24 jam.',
                ),
                const _HelpTile(
                  icon: Icons.card_giftcard_outlined,
                  title: 'Penukaran Reward',
                  body:
                      'Pilih reward pada tab Reward. Setelah ditukar, kode voucher tersimpan di Riwayat Penukaran.',
                ),
                const _HelpTile(
                  icon: Icons.workspace_premium_outlined,
                  title: 'Tingkatan Level',
                  body:
                      'Pemula (0–499 poin), Penjaga Bumi (500–999 poin), dan Eco Warrior (1.000+ poin).',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.eco_rounded,
            size: 30,
            color: AppColors.primary,
          ),
        ),
        title: const Text('Go Green', textAlign: TextAlign.center),
        content: const Text(
          'Versi 1.0.0\n\nAplikasi pemilahan sampah dan pengumpulan poin ramah lingkungan untuk kebiasaan kecil yang berdampak besar bagi bumi.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.dangerContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.logout_rounded,
            size: 28,
            color: AppColors.dangerDark,
          ),
        ),
        title: const Text('Keluar dari akun?', textAlign: TextAlign.center),
        content: const Text(
          'Kamu perlu masuk lagi untuk melanjutkan.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerDark,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AppStore>().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final weight = store.totalWeightKg;
    final weightLabel = weight == weight.roundToDouble()
        ? '${weight.round()}'
        : weight.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _header(context, store),
            ContentWidth(
              maxWidth: 640,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StatTile(
                              label: 'Poin',
                              value: AppFormat.number(store.points),
                              icon: Icons.stars_rounded,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: StatTile(
                              label: 'Aktivitas',
                              value: '${store.totalActivities}',
                              icon: Icons.task_alt_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: StatTile(
                              label: 'Sampah (kg)',
                              value: weightLabel,
                              icon: Icons.scale_rounded,
                              color: AppIcons.categoryColor('Plastik'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _MenuGroup(
                      title: 'Akun',
                      items: [
                        _MenuItem(
                          Icons.edit_rounded,
                          'Edit Profil',
                          () => _openEditProfile(context),
                        ),
                        _MenuItem(
                          Icons.lock_outline_rounded,
                          'Ganti Password',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChangePasswordScreen(),
                            ),
                          ),
                        ),
                        _MenuItem(
                          Icons.confirmation_number_outlined,
                          'Riwayat Penukaran',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RedemptionHistoryScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _MenuGroup(
                      title: 'Lainnya',
                      items: [
                        _MenuItem(
                          Icons.notifications_none_rounded,
                          'Notifikasi',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationListScreen(),
                            ),
                          ),
                        ),
                        _MenuItem(
                          Icons.help_outline_rounded,
                          'Bantuan',
                          () => _showHelpSheet(context),
                        ),
                        _MenuItem(
                          Icons.info_outline_rounded,
                          'Tentang Aplikasi',
                          () => _showAboutDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ElevatedButton.icon(
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: const Text('Keluar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.dangerContainer,
                        foregroundColor: AppColors.dangerDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // TODO(logic): ambil versi dari package info.
                    Text(
                      'Go Green • Versi 1.0.0',
                      textAlign: TextAlign.center,
                      style: AppText.caption,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppStore store) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight, width: 3),
            ),
            child: const ExcludeSemantics(
              child: Icon(
                Icons.person_rounded,
                size: 54,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            store.user.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.h2,
          ),
          const SizedBox(height: 2),
          Text(store.user.email, style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.accentContainer,
              borderRadius: AppRadius.xlAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  store.level,
                  style: AppText.caption.copyWith(
                    color: AppColors.warningText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Edit Profil',
            icon: Icons.edit_rounded,
            variant: AppButtonVariant.secondary,
            expanded: false,
            onPressed: () => _openEditProfile(context),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.title, this.onTap);
  final IconData icon;
  final String title;
  final VoidCallback onTap;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title,
            style: AppText.label.copyWith(color: AppColors.textSecondary),
          ),
        ),
        // Material (bukan Container berwarna) agar ripple ListTile terlihat.
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.lgAll,
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 72,
                    endIndent: AppSpacing.lg,
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  minVerticalPadding: AppSpacing.sm,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      items[i].icon,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(items[i].title, style: AppText.label),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onTap: items[i].onTap,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HelpTile extends StatelessWidget {
  const _HelpTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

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
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.label),
                const SizedBox(height: 2),
                Text(body, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
