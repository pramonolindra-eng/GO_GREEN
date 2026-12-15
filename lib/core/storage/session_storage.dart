import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';

/// Abstraksi penyimpanan sesi lokal (token, snapshot user, bookmark, notif).
abstract class SessionStorage {
  Future<String?> readToken();
  Future<void> writeToken(String? token);

  Future<bool> readLoggedIn();
  Future<void> writeLoggedIn(bool value);

  Future<User?> readUser();
  Future<void> writeUser(User? user);

  Future<Set<String>> readBookmarkedArticleIds();
  Future<void> writeBookmarkedArticleIds(Set<String> ids);

  Future<Set<String>> readReadNotificationIds();
  Future<void> writeReadNotificationIds(Set<String> ids);

  Future<void> clearSession();
}

/// Implementasi [SessionStorage]: token disimpan di secure storage,
/// data non-sensitif (user, bookmark, notifikasi) di [SharedPreferences].
///
/// Jika secure storage tidak tersedia (mis. web tanpa secure context),
/// token otomatis jatuh kembali ke [SharedPreferences].
class PrefsSessionStorage implements SessionStorage {
  PrefsSessionStorage(this._prefs, {FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  static const _keyToken = 'auth_token';
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyUser = 'user_json';
  static const _keyBookmarks = 'bookmarked_article_ids';
  static const _keyReadNotifications = 'read_notification_ids';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  static Future<PrefsSessionStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PrefsSessionStorage(prefs);
  }

  @override
  Future<String?> readToken() async {
    final legacy = _prefs.getString(_keyToken);
    try {
      final secured = await _secure.read(key: _keyToken);
      if (secured != null && secured.isNotEmpty) {
        if (legacy != null) await _prefs.remove(_keyToken);
        return secured;
      }
    } catch (_) {
      return legacy;
    }

    // Migrasi token lama yang masih tersimpan plaintext.
    if (legacy == null || legacy.isEmpty) return null;
    try {
      await _secure.write(key: _keyToken, value: legacy);
      await _prefs.remove(_keyToken);
    } catch (_) {
      // Biarkan token lama terpakai bila secure storage gagal.
    }
    return legacy;
  }

  @override
  Future<void> writeToken(String? token) async {
    if (token == null || token.isEmpty) {
      try {
        await _secure.delete(key: _keyToken);
      } catch (_) {}
      await _prefs.remove(_keyToken);
      return;
    }
    try {
      await _secure.write(key: _keyToken, value: token);
      await _prefs.remove(_keyToken);
    } catch (_) {
      await _prefs.setString(_keyToken, token);
    }
  }

  @override
  Future<bool> readLoggedIn() async => _prefs.getBool(_keyLoggedIn) ?? false;

  @override
  Future<void> writeLoggedIn(bool value) async {
    await _prefs.setBool(_keyLoggedIn, value);
  }

  @override
  Future<User?> readUser() async {
    final raw = _prefs.getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return User.fromJson(decoded);
      }
      if (decoded is Map) {
        return User.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  @override
  Future<void> writeUser(User? user) async {
    if (user == null) {
      await _prefs.remove(_keyUser);
    } else {
      await _prefs.setString(_keyUser, jsonEncode(user.toJson()));
    }
  }

  @override
  Future<Set<String>> readBookmarkedArticleIds() async =>
      (_prefs.getStringList(_keyBookmarks) ?? const <String>[]).toSet();

  @override
  Future<void> writeBookmarkedArticleIds(Set<String> ids) async {
    await _prefs.setStringList(_keyBookmarks, ids.toList());
  }

  @override
  Future<Set<String>> readReadNotificationIds() async =>
      (_prefs.getStringList(_keyReadNotifications) ?? const <String>[]).toSet();

  @override
  Future<void> writeReadNotificationIds(Set<String> ids) async {
    await _prefs.setStringList(_keyReadNotifications, ids.toList());
  }

  @override
  Future<void> clearSession() async {
    try {
      await _secure.delete(key: _keyToken);
    } catch (_) {}
    await _prefs.remove(_keyToken);
    await _prefs.remove(_keyLoggedIn);
    await _prefs.remove(_keyUser);
  }
}

/// Implementasi in-memory untuk unit/widget test tanpa plugin platform.
class MemorySessionStorage implements SessionStorage {
  String? _token;
  bool _loggedIn = false;
  User? _user;
  Set<String> _bookmarks = {};
  Set<String> _readNotifications = {};

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String? token) async => _token = token;

  @override
  Future<bool> readLoggedIn() async => _loggedIn;

  @override
  Future<void> writeLoggedIn(bool value) async => _loggedIn = value;

  @override
  Future<User?> readUser() async => _user;

  @override
  Future<void> writeUser(User? user) async => _user = user;

  @override
  Future<Set<String>> readBookmarkedArticleIds() async => Set.of(_bookmarks);

  @override
  Future<void> writeBookmarkedArticleIds(Set<String> ids) async =>
      _bookmarks = Set.of(ids);

  @override
  Future<Set<String>> readReadNotificationIds() async =>
      Set.of(_readNotifications);

  @override
  Future<void> writeReadNotificationIds(Set<String> ids) async =>
      _readNotifications = Set.of(ids);

  @override
  Future<void> clearSession() async {
    _token = null;
    _loggedIn = false;
    _user = null;
  }
}
