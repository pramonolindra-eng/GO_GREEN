/// Validasi form yang dipakai beberapa layar.
class Validators {
  const Validators._();

  static const int activityDescriptionMin = 10;
  static const int activityDescriptionMax = 200;

  /// Validasi deskripsi aktivitas. Mengembalikan `null` jika valid.
  static String? activityDescription(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Deskripsi wajib diisi.';
    }
    if (text.length < activityDescriptionMin) {
      return 'Minimal $activityDescriptionMin karakter (${text.length}/$activityDescriptionMin).';
    }
    if (text.length > activityDescriptionMax) {
      return 'Maksimal $activityDescriptionMax karakter.';
    }
    return null;
  }

  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Nama wajib diisi.';
    if (text.length < 2) return 'Nama minimal 2 karakter.';
    if (text.length > 100) return 'Nama maksimal 100 karakter.';
    return null;
  }

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Email wajib diisi.';
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!pattern.hasMatch(text)) return 'Format email tidak valid.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password wajib diisi.';
    if (text.length < 6) return 'Password minimal 6 karakter.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return 'Konfirmasi password wajib diisi.';
    if (text != password) return 'Konfirmasi password tidak cocok.';
    return null;
  }

  static String? weightKg(String? value) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null) return 'Masukkan angka berat yang valid.';
    if (parsed <= 0) return 'Berat harus lebih dari 0 kg.';
    if (parsed > 1000) return 'Berat maksimal 1000 kg.';
    return null;
  }
}
