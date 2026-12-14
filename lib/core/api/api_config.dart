import 'package:flutter/foundation.dart';

/// Konfigurasi base URL API per platform & build environment.
///
/// Bisa di-override saat build/run via `--dart-define=API_BASE_URL=http://...`.
class ApiConfig {
  const ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Timeout standar untuk request JSON & upload.
  static const Duration timeout = Duration(seconds: 15);

  /// Base URL default sesuai platform target saat development lokal.
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _normalize(_envBaseUrl);
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  /// Apakah aplikasi dikonfigurasi untuk memakai backend API live.
  ///
  /// Default `false` agar mode demo/offline (SeedData) tetap berfungsi langsung
  /// sebelum server Laravel dijalankan. Aktifkan dengan
  /// `--dart-define=USE_LIVE_API=true` atau `--dart-define=API_BASE_URL=...`.
  static bool get useLiveApi =>
      const bool.fromEnvironment('USE_LIVE_API') || _envBaseUrl.isNotEmpty;

  static String _normalize(String url) {
    final trimmed = url.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
