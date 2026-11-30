import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/app_user.dart';

class SessionSnapshot {
  const SessionSnapshot({this.token, this.user});

  final String? token;
  final AppUser? user;

  bool get isValid => token != null && token!.isNotEmpty && user != null;
}

/// Persists the session without ever touching a database table (§7.3).
/// Secure storage is preferred; shared preferences is the fallback for
/// platforms where the keychain is unavailable (web, unit tests).
class SessionStore {
  SessionStore({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  static const _tokenKey = 'tsun.session.token';
  static const _userKey = 'tsun.session.user';

  final FlutterSecureStorage _secure;

  Future<SessionSnapshot> read() async {
    try {
      final token = await _secure.read(key: _tokenKey);
      final userRaw = await _secure.read(key: _userKey);
      if (token != null && userRaw != null) {
        final decoded = jsonDecode(userRaw);
        if (decoded is Map<String, dynamic>) {
          return SessionSnapshot(
            token: token,
            user: AppUser.fromJson(decoded),
          );
        }
      }
    } catch (_) {
      // fall through to the shared-preferences fallback
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final userRaw = prefs.getString(_userKey);
      if (token == null || userRaw == null) return const SessionSnapshot();
      final decoded = jsonDecode(userRaw);
      if (decoded is Map<String, dynamic>) {
        return SessionSnapshot(token: token, user: AppUser.fromJson(decoded));
      }
    } catch (_) {
      // no persistence available — session stays in memory
    }
    return const SessionSnapshot();
  }

  Future<void> write({required String token, required AppUser user}) async {
    final userRaw = jsonEncode(user.toJson());
    try {
      await _secure.write(key: _tokenKey, value: token);
      await _secure.write(key: _userKey, value: userRaw);
    } catch (_) {
      // ignore, the fallback below still runs
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, userRaw);
    } catch (_) {
      // in-memory only
    }
  }

  Future<void> clear() async {
    try {
      await _secure.delete(key: _tokenKey);
      await _secure.delete(key: _userKey);
    } catch (_) {
      // ignore
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    } catch (_) {
      // ignore
    }
  }
}
