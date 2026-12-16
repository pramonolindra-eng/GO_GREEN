import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../core/api/api.dart';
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
  final _desc = TextEditingController();
  final _weight = TextEditingController();
  CameraController? _camera;
  String? _cameraError;
  String? _category;
  Uint8List? _photoBytes;
  DateTime? _capturedAt;
  Position? _position;
  bool _isCapturing = false;
  bool _isSubmitting = false;
  String? _descError;
  String? _weightError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final store = context.read<AppStore>();
      _category = store.activityCategories.firstOrNull?.name;
      store.loadActivityCategories().then((_) {
        if (mounted && _photoBytes == null) {
          setState(
              () => _category = store.activityCategories.firstOrNull?.name);
        }
      });
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('Kamera tidak ditemukan.');
      final selectedCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first);
      final camera = CameraController(selectedCamera, ResolutionPreset.high,
          enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      setState(() {
        _camera = camera;
        _cameraError = null;
      });
    } on CameraException catch (error) {
      if (mounted) {
        setState(() =>
            _cameraError = error.description ?? 'Izin kamera diperlukan.');
      }
    } catch (_) {
      if (mounted) {
        setState(
            () => _cameraError = 'Kamera tidak tersedia pada perangkat ini.');
      }
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    _desc.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<Position> _getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Aktifkan GPS untuk mengambil foto pengajuan.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError(
          'Izin lokasi diperlukan agar pengajuan dapat diverifikasi.');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
    );
  }

  Future<void> _capture() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || _isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final file = await camera.takePicture();
      final capturedAt = DateTime.now().toUtc();
      final position = await _getPosition();
      if (position.accuracy > 200) {
        throw StateError(
            'Sinyal GPS belum cukup akurat. Coba ambil foto di area terbuka.');
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _capturedAt = capturedAt;
        _position = position;
      });
    } catch (error) {
      _message(
          error is StateError
              ? error.message
              : 'Foto atau lokasi gagal diambil. Coba lagi.',
          error: true);
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _retake() => setState(() {
        _photoBytes = null;
        _capturedAt = null;
        _position = null;
      });

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final descError = Validators.activityDescription(_desc.text);
    final weightError = Validators.weightKg(_weight.text);
    setState(() {
      _descError = descError;
      _weightError = weightError;
    });
    if (descError != null || weightError != null) return;
    final photo = _photoBytes;
    final capturedAt = _capturedAt;
    final position = _position;
    final category = _category;
    if (photo == null ||
        capturedAt == null ||
        position == null ||
        category == null) {
      return;
    }
    final weightText = _weight.text.trim().replaceAll(',', '.');
    setState(() => _isSubmitting = true);
    try {
      final activity = await context.read<AppStore>().submitActivity(
            category: category,
            description: _desc.text,
            photoBytes: photo,
            photoName: 'go-green-${capturedAt.millisecondsSinceEpoch}.jpg',
            capturedAt: capturedAt,
            latitude: position.latitude,
            longitude: position.longitude,
            locationAccuracyM: position.accuracy,
            locationCapturedAt: position.timestamp.toUtc(),
            weightKg: weightText.isEmpty ? null : double.tryParse(weightText),
          );
      if (!mounted) return;
      AppSnackBar.success(
          context, 'Foto terkirim. Status: ${activity.status.label}.');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _descError = e.firstFieldError('description') ?? _descError;
        _weightError = e.firstFieldError('weight_kg') ?? _weightError;
      });
      _message(e.message, error: true);
    } catch (_) {
      if (mounted) {
        _message('Gagal mengirim pengajuan. Coba lagi.', error: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _message(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.dangerDark : AppColors.primary,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final categories = store.activityCategories;
    _category ??= categories.firstOrNull?.name;
    final hasPhoto = _photoBytes != null && _position != null;
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(child: Text('Ajukan Sampah', style: AppText.h1)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ContentWidth(
                    maxWidth: 600,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _photoArea(),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            label: hasPhoto
                                ? 'Ambil Ulang'
                                : 'Ambil Foto dengan Kamera',
                            icon: Icons.photo_camera_outlined,
                            variant: AppButtonVariant.secondary,
                            isLoading: _isCapturing,
                            onPressed:
                                _isSubmitting || _isCapturing || _camera == null
                                    ? null
                                    : (hasPhoto ? _retake : _capture),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Kategori Sampah', style: AppText.h3),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final category in categories)
                              AppChoiceChip(
                                label: category.name,
                                icon: AppIcons.category(category.name),
                                selected: category.name == _category,
                                onSelected: () {
                                  if (!_isSubmitting) {
                                    setState(() => _category = category.name);
                                  }
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          label: 'Perkiraan Berat (kg) - Opsional',
                          hint: 'Contoh: 1.5',
                          controller: _weight,
                          enabled: !_isSubmitting,
                          errorText: _weightError,
                          prefixIcon: Icons.scale_rounded,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (value) {
                            if (_weightError != null) {
                              setState(() =>
                                  _weightError = Validators.weightKg(value));
                            }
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
                            if (_descError != null) {
                              setState(() => _descError =
                                  Validators.activityDescription(value));
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _pointsInfo(_category == null
                            ? 0
                            : categories
                                .firstWhere((c) => c.name == _category)
                                .estimatedPoints),
                      ],
                    ),
                  ),
                ),
              ),
              StickyActionBar(
                child: AppButton(
                  label: 'Kirim untuk Analisis Otomatis',
                  icon: Icons.send_rounded,
                  isLoading: _isSubmitting,
                  onPressed: hasPhoto && _category != null ? _submit : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoArea() {
    final photo = _photoBytes;
    final position = _position;
    final captured = _capturedAt;
    return Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Material(
                color: AppColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.lgAll,
                    side: const BorderSide(
                        color: AppColors.primaryLight, width: 2)),
                child: photo != null && position != null && captured != null
                    ? Stack(fit: StackFit.expand, children: [
                        Image.memory(photo, fit: BoxFit.cover),
                        Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .68),
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                  '${captured.toLocal()}\n${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)} ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ GPS ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±${position.accuracy.toStringAsFixed(0)} m',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            )),
                      ])
                    : _camera?.value.isInitialized == true
                        ? CameraPreview(_camera!)
                        : Center(
                            child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.camera_alt_outlined,
                                          size: 42, color: AppColors.primary),
                                      const SizedBox(height: 8),
                                      Text(
                                          _cameraError ??
                                              'Menyiapkan kamera...',
                                          textAlign: TextAlign.center),
                                      if (_cameraError != null)
                                        TextButton(
                                            onPressed: _initializeCamera,
                                            child: const Text('Coba lagi')),
                                    ]))),
              ),
            )));
  }

  Widget _pointsInfo(int points) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
            color: AppColors.primaryContainer, borderRadius: AppRadius.mdAll),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Estimasi $points poin',
                    style:
                        AppText.label.copyWith(color: AppColors.primaryDark)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                    'Poin hanya diberikan jika foto lolos analisis otomatis. Foto buram diminta untuk diambil ulang.',
                    style: AppText.caption
                        .copyWith(color: AppColors.textPrimary, height: 1.5)),
              ])),
        ]),
      );
}
