import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/api/api.dart';
import '../data/categories.dart';
import '../state/state.dart';
import '../theme.dart';
import '../utils/validators.dart';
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
  final _picker = ImagePicker();
  final _desc = TextEditingController();
  final _weight = TextEditingController();

  String _category = kActivityCategories.first.name;
  Uint8List? _photoBytes;
  String? _photoName;
  bool _isPicking = false;
  bool _isSubmitting = false;
  String? _descError;
  String? _weightError;

  @override
  void dispose() {
    _desc.dispose();
    _weight.dispose();
    super.dispose();
  }

  bool get _canUseCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _chooseSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_canUseCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil dari kamera'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );

    if (source == null || !mounted) return;
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _isPicking = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );

      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _photoBytes = bytes;
        _photoName = file.name;
      });
    } on PlatformException catch (error) {
      _showMessage(
        'Gagal mengambil foto: ${error.message ?? error.code}',
        isError: true,
      );
    } catch (_) {
      _showMessage('Foto tidak bisa dibuka. Coba lagi.', isError: true);
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _clearPhoto() {
    setState(() {
      _photoBytes = null;
      _photoName = null;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final error = Validators.activityDescription(_desc.text);
    final weightErr = Validators.weightKg(_weight.text);
    setState(() {
      _descError = error;
      _weightError = weightErr;
    });
    if (error != null || weightErr != null) return;

    final weightText = _weight.text.trim().replaceAll(',', '.');
    final parsedWeight = weightText.isEmpty ? null : double.tryParse(weightText);

    setState(() => _isSubmitting = true);
    try {
      await context.read<AppStore>().submitActivity(
            category: _category,
            description: _desc.text,
            photoBytes: _photoBytes,
            photoName: _photoName,
            weightKg: parsedWeight,
          );
      if (!mounted) return;
      AppSnackBar.success(context, 'Aktivitas terkirim!');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _descError = e.firstFieldError('description') ?? _descError;
        _weightError = e.firstFieldError('weight_kg') ?? _weightError;
      });
      _showMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Gagal mengirim aktivitas. Coba lagi.', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.fixed,
          content: Text(message),
          backgroundColor: isError ? AppColors.dangerDark : AppColors.primary,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoBytes != null;

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Tutup',
            icon: const Icon(Icons.close_rounded),
            onPressed: _isSubmitting ? null : () => Navigator.pop(context),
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
                _photoArea(hasPhoto),
                const SizedBox(height: AppSpacing.xl),
                Text('Kategori Sampah', style: AppText.h3),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final c in kActivityCategories)
                      AppChoiceChip(
                        label: c.name,
                        icon: AppIcons.category(c.name),
                        selected: c.name == _category,
                        onSelected: () {
                          if (_isSubmitting) return;
                          setState(() => _category = c.name);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Perkiraan Berat (kg) • Opsional',
                  hint: 'Contoh: 1.5',
                  controller: _weight,
                  enabled: !_isSubmitting,
                  errorText: _weightError,
                  prefixIcon: Icons.scale_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (value) {
                    if (_weightError == null) return;
                    setState(() => _weightError = Validators.weightKg(value));
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Deskripsi',
                  hint: 'Ceritakan kegiatanmu...',
                  controller: _desc,
                  enabled: !_isSubmitting,
                  errorText: _descError,
                  maxLines: 4,
                  maxLength: Validators.activityDescriptionMax,
                  keyboardType: TextInputType.multiline,
                  onChanged: (value) {
                    if (_descError == null) return;
                    setState(
                      () => _descError = Validators.activityDescription(value),
                    );
                  },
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
                isLoading: _isSubmitting,
                onPressed: hasPhoto ? _submit : null,
              ),
              if (!hasPhoto)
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
      ),
    );
  }

  Widget _photoArea(bool hasPhoto) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Material(
            color: hasPhoto ? const Color(0xFFE6EBE6) : AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: const BorderSide(color: AppColors.primaryLight, width: 2),
            ),
            child: InkWell(
              onTap: (_isSubmitting || hasPhoto || _isPicking)
                  ? null
                  : _chooseSource,
              child: _isPicking
                  ? const Center(child: CircularProgressIndicator())
                  : hasPhoto
                      ? _photoFilled()
                      : _photoEmpty(),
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
      fit: StackFit.expand,
      children: [
        Image.memory(
          _photoBytes!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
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
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.55),
                ],
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.image_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _photoName ?? 'Foto siap diupload',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: Colors.white),
                  ),
                ),
                IconButton(
                  tooltip: 'Ganti foto',
                  onPressed: _isSubmitting ? null : _chooseSource,
                  icon: const Icon(Icons.sync_rounded, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Hapus foto',
                  onPressed: _isSubmitting ? null : _clearPhoto,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pointsInfo() {
    final points = categoryByName(_category).estimatedPoints;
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
                      '+$points poin',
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
