/// Exception terstruktur untuk error komunikasi dengan Go Green API.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 422;
  bool get isRateLimited => statusCode == 429;

  /// Ambil pesan error pertama untuk suatu field validasi (422).
  String? firstFieldError(String field) {
    final list = fieldErrors[field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  /// Mapping status HTTP + body JSON dari Laravel ke [ApiException].
  factory ApiException.fromResponse(
    int statusCode,
    Map<String, dynamic>? body,
  ) {
    final errors = <String, List<String>>{};
    final rawErrors = body?['errors'];
    if (rawErrors is Map) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        if (value is List) {
          errors['${entry.key}'] = value.map((e) => '$e').toList();
        } else if (value != null) {
          errors['${entry.key}'] = ['$value'];
        }
      }
    }

    final rawMessage = (body?['message'] as String?)?.trim();
    final message = (rawMessage != null && rawMessage.isNotEmpty)
        ? rawMessage
        : _defaultMessageForStatus(statusCode);

    return ApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: errors,
    );
  }

  static String _defaultMessageForStatus(int statusCode) {
    return switch (statusCode) {
      401 => 'Sesi kamu sudah berakhir. Silakan masuk kembali.',
      403 => 'Kamu tidak memiliki izin untuk aksi ini.',
      404 => 'Data tidak ditemukan.',
      409 => 'Permintaan tidak dapat diproses karena konflik data.',
      422 => 'Data yang dikirim tidak valid.',
      429 => 'Terlalu banyak percobaan. Coba lagi beberapa saat.',
      >= 500 => 'Terjadi gangguan pada server. Coba lagi nanti.',
      _ => 'Terjadi kesalahan ($statusCode).',
    };
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
