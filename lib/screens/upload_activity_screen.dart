import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

class UploadActivityScreen extends StatefulWidget {
  const UploadActivityScreen({super.key});

  @override
  State<UploadActivityScreen> createState() => _UploadActivityScreenState();
}

class _UploadActivityScreenState extends State<UploadActivityScreen> {
  String _category = 'Plastik';
  final _desc = TextEditingController();
  bool _hasPhoto = false;

  final _categories = ['Plastik', 'Organik', 'Kertas', 'Elektronik', 'Logam'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Aktivitas')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _hasPhoto = true),
              child: Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryLight,
                    width: 2,
                  ),
                ),
                child: _hasPhoto
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('ðŸ“¸', style: TextStyle(fontSize: 72)),
                          const SizedBox(height: 8),
                          Text('Foto siap diupload',
                              style: GoogleFonts.poppins(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500)),
                          TextButton(
                            onPressed: () => setState(() => _hasPhoto = false),
                            child: const Text('Ganti Foto'),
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
                              style: GoogleFonts.poppins(
                                  color: AppColors.textGrey)),
                          Text('Bukti kegiatan kamu',
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: AppColors.textGrey)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Kategori Sampah',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final selected = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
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
                      c,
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
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Ceritakan kegiatanmu...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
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
                      'Aktivitas akan diverifikasi dalam 1x24 jam. Poin otomatis masuk setelah disetujui.',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _hasPhoto
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Aktivitas terkirim! ðŸŒ±'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text('Kirim Aktivitas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
