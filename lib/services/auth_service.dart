import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/auth_tokens.dart';
import '../models/auth_user.dart';
import '../utils/app_logger.dart';
import '../utils/env_config.dart';
import 'desktop_google_oauth.dart';
import 'security_service.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.isMissingConfig = false});

  final String message;
  final bool isMissingConfig;

  @override
  String toString() => message;
}

class AuthSignInResult {
  const AuthSignInResult({required this.user, required this.tokens});

  final AuthUser user;
  final AuthTokens tokens;
}

abstract class AuthService {
  Future<AuthUser?> restoreSession();
  Future<AuthSignInResult?> signInWithGoogle();
  Future<AuthTokens?> refreshTokenIfNeeded();
  Future<void> signOut();
}

class GoogleAuthService implements AuthService {
  GoogleAuthService({
    required SecurityService securityService,
    required EnvConfig envConfig,
    Dio? dio,
    DesktopGoogleOAuth? desktopOAuth,
  }) : _securityService = securityService,
       _envConfig = envConfig,
       _dio = dio ?? Dio(),
       _desktopOAuth = desktopOAuth ?? DesktopGoogleOAuth(dio: dio);

  static const List<String> requiredScopes = <String>[
    'openid',
    'email',
    'profile',
    'https://www.googleapis.com/auth/youtube',
  ];

  final SecurityService _securityService;
  final EnvConfig _envConfig;
  final Dio _dio;
  final DesktopGoogleOAuth _desktopOAuth;

  bool _googleSignInInitialized = false;

  bool get _usesLoopbackOAuth =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) return;
    String? clientId;
    if (kIsWeb && _envConfig.webClientId.isNotEmpty) {
      clientId = _envConfig.webClientId;
    } else if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS) &&
        _envConfig.iosClientId.isNotEmpty) {
      clientId = _envConfig.iosClientId;
    }
    await GoogleSignIn.instance.initialize(
      clientId: clientId,
      serverClientId: _envConfig.webClientId.isNotEmpty
          ? _envConfig.webClientId
          : null,
    );
    _googleSignInInitialized = true;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final storedUser = await _securityService.readUser();
    final storedTokens = await _securityService.readTokens();
    if (storedUser == null || storedTokens == null) {
      return null;
    }

    if (storedUser.isDemo) {
      return storedUser;
    }

    if (storedTokens.isExpired) {
      final refreshed = await refreshTokenIfNeeded();
      if (refreshed == null) {
        return null;
      }
    }
    return storedUser;
  }

  @override
  Future<AuthSignInResult?> signInWithGoogle() async {
    if (_usesLoopbackOAuth) {
      return _signInDesktopLoopback();
    }
    return _signInNativeGoogle();
  }

  Future<AuthSignInResult?> _signInDesktopLoopback() async {
    if (!_envConfig.hasDesktopCredentials) {
      throw const AuthException(
        'Missing GOOGLE_DESKTOP_CLIENT_ID in .env',
        isMissingConfig: true,
      );
    }

    final tokens = await _desktopOAuth.signIn(
      clientId: _envConfig.desktopClientId,
      clientSecret: _envConfig.desktopClientSecret,
      scopes: requiredScopes,
    );
    if (tokens == null) return null;

    await _securityService.saveTokens(tokens);
    final user = await _fetchOpenIdUserInfo(tokens.accessToken);
    await _securityService.saveUser(user);
    return AuthSignInResult(user: user, tokens: tokens);
  }

  Future<AuthSignInResult?> _signInNativeGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();
    } catch (e) {
      throw AuthException(
        'Google Sign-In initialization failed: $e',
        isMissingConfig: true,
      );
    }

    GoogleSignInAccount? account;
    if (GoogleSignIn.instance.supportsAuthenticate()) {
      try {
        account = await GoogleSignIn.instance.authenticate(
          scopeHint: requiredScopes,
        );
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return null;
        }
        throw AuthException(e.description ?? e.code.name);
      }
    } else {
      final lightweight = GoogleSignIn.instance
          .attemptLightweightAuthentication();
      if (lightweight != null) {
        account = await lightweight;
      }
    }

    if (account == null) return null;

    final authClient = account.authorizationClient;
    final clientAuth =
        await authClient.authorizationForScopes(requiredScopes) ??
        await authClient.authorizeScopes(requiredScopes);

    final tokens = AuthTokens(
      accessToken: clientAuth.accessToken,
      idToken: account.authentication.idToken,
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 55)),
      scopes: requiredScopes,
    );

    final user = AuthUser(
      id: account.id,
      email: account.email,
      displayName: account.displayName ?? account.email,
      photoUrl: account.photoUrl,
    );

    await _securityService.saveTokens(tokens);
    await _securityService.saveUser(user);
    return AuthSignInResult(user: user, tokens: tokens);
  }

  Future<AuthUser> _fetchOpenIdUserInfo(String accessToken) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://openidconnect.googleapis.com/v1/userinfo',
      options: Options(
        headers: <String, String>{'Authorization': 'Bearer $accessToken'},
      ),
    );
    final data = response.data ?? const <String, dynamic>{};
    final email = (data['email'] as String?) ?? '';
    return AuthUser(
      id: (data['sub'] as String?) ?? email,
      email: email,
      displayName: (data['name'] as String?) ?? email,
      photoUrl: data['picture'] as String?,
    );
  }

  @override
  Future<AuthTokens?> refreshTokenIfNeeded() async {
    final existing = await _securityService.readTokens();
    if (existing == null) return null;
    if (!existing.isExpired) return existing;

    if (_usesLoopbackOAuth && existing.refreshToken != null) {
      try {
        final refreshed = await _desktopOAuth.refreshToken(
          clientId: _envConfig.desktopClientId,
          clientSecret: _envConfig.desktopClientSecret,
          refreshToken: existing.refreshToken!,
          scopes: requiredScopes,
        );
        if (refreshed != null) {
          await _securityService.saveTokens(refreshed);
          return refreshed;
        }
      } catch (e) {
        appLogger.w('Desktop token refresh failed: $e');
      }
      return null;
    }

    if (!_usesLoopbackOAuth) {
      try {
        await _ensureGoogleSignInInitialized();
        final lightweight = GoogleSignIn.instance
            .attemptLightweightAuthentication();
        final account = lightweight == null ? null : await lightweight;
        if (account != null) {
          final auth = await account.authorizationClient.authorizationForScopes(
            requiredScopes,
          );
          if (auth != null) {
            final updated = existing.copyWith(
              accessToken: auth.accessToken,
              expiresAt: DateTime.now().toUtc().add(
                const Duration(minutes: 55),
              ),
            );
            await _securityService.saveTokens(updated);
            return updated;
          }
        }
      } catch (e) {
        appLogger.w('Native token refresh failed: $e');
      }
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    await _securityService.clearAll();
    if (!_usesLoopbackOAuth && _googleSignInInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (e) {
        appLogger.w('GoogleSignIn signOut error: $e');
      }
    }
  }
}
