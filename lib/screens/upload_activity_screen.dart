import 'package:flutter/material.dart';

import '../theme.dart';
import '../data/dummy_data.dart';
import '../widgets/app_button.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/app_text_field.dart';
import '../widgets/content_width.dart';
import '../widgets/filter_chips.dart';
import '../widgets/sticky_action_bar.dart';

class UploadActivityScreen extends StatefulWidget {
  const UploadActivityScreen({super.key});

  @override
  State<UploadActivityScreen> createState() => _UploadActivityScreenState();
}

class _UploadActivityScreenState extends State<UploadActivityScreen> {
  String _category = 'Plastik';
  final _desc = TextEditingController();
  bool _hasPhoto = false;
  bool _isLoading = false;

  final _categories = ['Plastik', 'Organik', 'Kertas', 'Elektronik', 'Logam'];

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  /// Estimasi diambil dari poin aktivitas contoh di DummyData (bukan angka baru).
  int? get _estimatedPoints {
    for (final a in DummyData.activities) {
      if (a['category'] == _category) return a['points'] as int;
    }
    return null;
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    // TODO(logic): kirim aktivitas ke server; delay ini hanya simulasi loading.
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    AppSnackBar.success(context, 'Aktivitas terkirim!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Tutup',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Upload Aktivitas'),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ContentWidth(
          maxWidth: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _photoArea(),
              const SizedBox(height: AppSpacing.xl),
              Text('Kategori Sampah', style: AppText.h3),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final c in _categories)
                    AppChoiceChip(
                      label: c,
                      icon: AppIcons.category(c),
                      selected: c == _category,
                      onSelected: () => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Deskripsi',
                hint: 'Ceritakan kegiatanmu...',
                controller: _desc,
                maxLines: 4,
                maxLength: 200,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: AppSpacing.lg),
              _pointsInfo(),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
      bottomNavigationBar: StickyActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: 'Kirim Aktivitas',
              icon: Icons.send_rounded,
              isLoading: _isLoading,
              onPressed: _hasPhoto ? _submit : null,
            ),
            if (!_hasPhoto)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  'Tambahkan foto bukti untuk mengirim aktivitas.',
                  textAlign: TextAlign.center,
                  style: AppText.caption,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoArea() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Material(
            color: _hasPhoto ? const Color(0xFFE6EBE6) : AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: const BorderSide(color: AppColors.primaryLight, width: 2),
            ),
            child: InkWell(
              // TODO(logic): buka kamera / galeri (image picker).
              onTap: _hasPhoto ? null : () => setState(() => _hasPhoto = true),
              child: _hasPhoto ? _photoFilled() : _photoEmpty(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_a_photo_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Ketuk untuk ambil foto',
              textAlign: TextAlign.center,
              style: AppText.label,
            ),
            const SizedBox(height: 2),
            Text(
              'Bukti kegiatan kamu',
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'JPG/PNG, maks 5 MB',
              textAlign: TextAlign.center,
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoFilled() {
    return Stack(
      children: [
        const Center(
          child: ExcludeSemantics(
            child: Icon(
              Icons.image_rounded,
              size: 96,
              color: Color(0xFF9AA39A),
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.md,
          top: AppSpacing.md,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: AppRadius.xlAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: AppSpacing.xs + 2),
                Text(
                  'Foto siap diupload',
                  style: AppText.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: AppSpacing.md,
          bottom: AppSpacing.md,
          child: ElevatedButton.icon(
            // TODO(logic): pilih foto pengganti.
            onPressed: () => setState(() => _hasPhoto = false),
            icon: const Icon(Icons.sync_rounded, size: 18),
            label: const Text('Ganti Foto'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pointsInfo() {
    final points = _estimatedPoints;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      'Estimasi poin',
                      style: AppText.label.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Text(
                      points == null
                          ? 'Ditentukan saat verifikasi'
                          : '+$points poin',
                      style: AppText.number(
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Aktivitas akan diverifikasi dalam 1x24 jam. Poin otomatis masuk setelah disetujui.',
                  style: AppText.caption.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
