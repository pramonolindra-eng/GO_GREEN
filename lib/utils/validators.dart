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
}
