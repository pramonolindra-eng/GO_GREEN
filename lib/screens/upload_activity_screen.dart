import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/categories.dart';
import '../state/state.dart';
import '../theme.dart';
import '../utils/validators.dart';

class UploadActivityScreen extends StatefulWidget {
  const UploadActivityScreen({super.key});

  @override
  State<UploadActivityScreen> createState() => _UploadActivityScreenState();
}

class _UploadActivityScreenState extends State<UploadActivityScreen> {
  final _picker = ImagePicker();
  final _desc = TextEditingController();

  String _category = kActivityCategories.first.name;
  Uint8List? _photoBytes;
  String? _photoName;
  bool _isPicking = false;
  bool _isSubmitting = false;
  String? _descError;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  bool get _canUseCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _chooseSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textGrey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            if (_canUseCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text('Ambil dari kamera',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text('Pilih dari galeri',
                  style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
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
    setState(() => _descError = error);
    if (error != null) return;

    setState(() => _isSubmitting = true);

    // Simulasi proses unggah; nanti diganti pemanggilan API.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    context.read<AppStore>().addActivity(
          category: _category,
          description: _desc.text,
          photoUrl: _photoName,
        );

    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aktivitas terkirim! 🌱'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = categoryByName(_category);
    final hasPhoto = _photoBytes != null;

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Upload Aktivitas')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _photoArea(hasPhoto),
              const SizedBox(height: 24),
              Text('Kategori Sampah',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kActivityCategories.map((category) {
                  final selected = category.name == _category;
                  return GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () => setState(() => _category = category.name),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.textGrey.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        '${category.icon}  ${category.name}',
                        style: GoogleFonts.poppins(
                          color: selected ? Colors.white : AppColors.textDark,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Deskripsi',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _desc,
                enabled: !_isSubmitting,
                maxLines: 4,
                maxLength: Validators.activityDescriptionMax,
                onChanged: (value) {
                  if (_descError == null) return;
                  setState(
                    () => _descError = Validators.activityDescription(value),
                  );
                },
                decoration: InputDecoration(
                  hintText: 'Ceritakan kegiatanmu...',
                  errorText: _descError,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Aktivitas akan diverifikasi dalam 1x24 jam. Poin otomatis '
                        'masuk setelah disetujui. Estimasi poin: '
                        '${selectedCategory.estimatedPoints} poin.',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (!hasPhoto)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Tambahkan foto bukti dulu sebelum mengirim.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (hasPhoto && !_isSubmitting) ? _submit : null,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim Aktivitas'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoArea(bool hasPhoto) {
    return InkWell(
      onTap: (_isSubmitting || hasPhoto || _isPicking) ? null : _chooseSource,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 220,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryLight,
            width: 2,
          ),
        ),
        child: _isPicking
            ? const Center(child: CircularProgressIndicator())
            : hasPhoto
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        _photoBytes!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          color: Colors.black.withValues(alpha: 0.45),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _photoName ?? 'Foto siap diupload',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _isSubmitting ? null : _chooseSource,
                                child: const Text('Ganti'),
                              ),
                              IconButton(
                                onPressed: _isSubmitting ? null : _clearPhoto,
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.white),
                                tooltip: 'Hapus foto',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.camera_alt_outlined,
                          size: 56, color: AppColors.primaryLight),
                      const SizedBox(height: 12),
                      Text('Tap untuk ambil foto',
                          style:
                              GoogleFonts.poppins(color: AppColors.textGrey)),
                      Text('Bukti kegiatan kamu',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textGrey)),
                    ],
                  ),
      ),
    );
  }
}
