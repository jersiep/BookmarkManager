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
    final serverClientId = _envConfig.webClientId.isNotEmpty
        ? _envConfig.webClientId
        : null;
    appLogger.i(
      'Initializing GoogleSignIn: platform=$defaultTargetPlatform, '
      'hasClientId=${clientId != null}, hasServerClientId=${serverClientId != null}',
    );
    await GoogleSignIn.instance.initialize(
      clientId: clientId,
      serverClientId: serverClientId,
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

    final user = await _fetchOpenIdUserInfo(tokens.accessToken);
    await _securityService.saveTokens(tokens);
    await _securityService.saveUser(user);
    return AuthSignInResult(user: user, tokens: tokens);
  }

  Future<AuthSignInResult?> _signInNativeGoogle() async {
    // google_sign_in_ios throws NSInvalidArgumentException inside authenticate()
    // when neither clientId nor Info.plist GIDClientID is configured.
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS) &&
        _envConfig.iosClientId.isEmpty) {
      throw const AuthException(
        'Missing GOOGLE_IOS_CLIENT_ID in .env',
        isMissingConfig: true,
      );
    }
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
      appLogger.i('GoogleSignIn: starting authenticate()');
      try {
        account = await GoogleSignIn.instance.authenticate(
          scopeHint: requiredScopes,
        );
        appLogger.i('GoogleSignIn: authenticate() succeeded for ${account.email}');
      } on GoogleSignInException catch (e) {
        appLogger.w(
          'GoogleSignIn authenticate() failed: code=${e.code.name}, '
          'description=${e.description}, details=${e.details}',
        );
        if (e.code == GoogleSignInExceptionCode.canceled &&
            !_isNonUserCancelError(e.description)) {
          return null;
        }
        throw AuthException(_formatNativeGoogleError(e));
      }
    } else {
      appLogger.i('GoogleSignIn: trying attemptLightweightAuthentication()');
      final lightweight = GoogleSignIn.instance
          .attemptLightweightAuthentication();
      if (lightweight != null) {
        account = await lightweight;
      }
    }

    if (account == null) {
      appLogger.i('GoogleSignIn: account is null after authentication');
      return null;
    }

    final authClient = account.authorizationClient;
    appLogger.i('GoogleSignIn: requesting scope authorization for ${account.email}');
    final GoogleSignInClientAuthorization clientAuth;
    try {
      clientAuth =
          await authClient.authorizationForScopes(requiredScopes) ??
          await authClient.authorizeScopes(requiredScopes);
      appLogger.i(
        'GoogleSignIn: authorized scopes cleanly (hasAccessToken=${clientAuth.accessToken.isNotEmpty}, '
        'hasIdToken=${account.authentication.idToken != null})',
      );
    } on GoogleSignInException catch (e) {
      appLogger.w(
        'GoogleSignIn scope authorization failed: code=${e.code.name}, '
        'description=${e.description}, details=${e.details}',
      );
      if (e.code == GoogleSignInExceptionCode.canceled &&
          !_isNonUserCancelError(e.description)) {
        return null;
      }
      throw AuthException(_formatNativeGoogleError(e));
    } catch (e) {
      appLogger.w('GoogleSignIn scope authorization error: $e');
      throw AuthException('Google scope authorization failed: $e');
    }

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

  static bool _isNonUserCancelError(String? description) {
    if (description == null || description.trim().isEmpty) return false;
    final lower = description.toLowerCase();
    return lower.contains('reauth') ||
        lower.contains('[10]') ||
        lower.contains('10:') ||
        lower.contains('developer') ||
        lower.contains('failed') ||
        lower.contains('error') ||
        lower.contains('blocked');
  }

  static String _formatNativeGoogleError(GoogleSignInException e) {
    final base = '${e.code.name}: ${e.description ?? e.details ?? e.code.name}';
    final desc = (e.description ?? '').toLowerCase();
    if (desc.contains('reauth') || desc.contains('[16]')) {
      return '$base\nVerify that an Android OAuth Client ID (matching your app package name and keystore SHA-1) exists in the same Google Cloud project as GOOGLE_WEB_CLIENT_ID and that this account is listed under OAuth Test Users.';
    }
    return base;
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
