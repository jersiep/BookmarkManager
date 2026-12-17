import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_tokens.dart';
import '../models/auth_user.dart';
import '../utils/app_logger.dart';

class SecurityService {
  SecurityService({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          );

  static const _tokensKey = 'bm_auth_tokens_v1';
  static const _userKey = 'bm_auth_user_v1';

  final FlutterSecureStorage _storage;
  AuthTokens? _cachedTokens;
  AuthUser? _cachedUser;

  Future<void> saveTokens(AuthTokens tokens) async {
    _cachedTokens = tokens;
    try {
      await _storage.write(key: _tokensKey, value: jsonEncode(tokens.toMap()));
    } catch (e) {
      appLogger.w('Failed to save tokens securely: $e');
    }
  }

  Future<AuthTokens?> readTokens() async {
    if (_cachedTokens != null) return _cachedTokens;
    try {
      final raw = await _storage.read(key: _tokensKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cachedTokens = AuthTokens.fromMap(decoded);
        return _cachedTokens;
      }
      return null;
    } catch (e) {
      appLogger.w('Failed to read tokens from secure storage: $e');
      return _cachedTokens;
    }
  }

  Future<void> saveUser(AuthUser user) async {
    _cachedUser = user;
    try {
      await _storage.write(key: _userKey, value: jsonEncode(user.toMap()));
    } catch (e) {
      appLogger.w('Failed to save user securely: $e');
    }
  }

  Future<AuthUser?> readUser() async {
    if (_cachedUser != null) return _cachedUser;
    try {
      final raw = await _storage.read(key: _userKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _cachedUser = AuthUser.fromMap(decoded);
        return _cachedUser;
      }
      return null;
    } catch (e) {
      appLogger.w('Failed to read user from secure storage: $e');
      return _cachedUser;
    }
  }

  Future<void> clearAll() async {
    _cachedTokens = null;
    _cachedUser = null;
    try {
      await _storage.delete(key: _tokensKey);
      await _storage.delete(key: _userKey);
    } catch (e) {
      appLogger.w('Failed to clear secure storage: $e');
    }
  }
}
