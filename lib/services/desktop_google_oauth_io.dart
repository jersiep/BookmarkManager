import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/auth_tokens.dart';

class DesktopGoogleOAuth {
  DesktopGoogleOAuth({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const _authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth';
  static const _tokenEndpoint = 'https://oauth2.googleapis.com/token';

  Future<AuthTokens?> signIn({
    required String clientId,
    required String clientSecret,
    required List<String> scopes,
  }) async {
    if (clientId.trim().isEmpty) {
      throw StateError('GOOGLE_DESKTOP_CLIENT_ID is not configured.');
    }

    final verifier = _randomUrlSafe(64);
    final challenge = base64UrlEncode(
      sha256.convert(ascii.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final state = _randomUrlSafe(24);

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final redirectUri = 'http://127.0.0.1:${server.port}/callback';

    try {
      final authUri = Uri.parse(_authEndpoint).replace(
        queryParameters: <String, String>{
          'client_id': clientId,
          'redirect_uri': redirectUri,
          'response_type': 'code',
          'scope': scopes.join(' '),
          'code_challenge': challenge,
          'code_challenge_method': 'S256',
          'state': state,
          'access_type': 'offline',
          'prompt': 'select_account consent',
        },
      );

      final launched = await launchUrl(
        authUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw StateError('Unable to open browser for Google authorization.');
      }

      final code = await _awaitCallbackCode(
        server,
        expectedState: state,
      ).timeout(const Duration(minutes: 3));
      if (code == null || code.isEmpty) {
        return null;
      }

      final response = await _dio.post<Map<String, dynamic>>(
        _tokenEndpoint,
        data: <String, String>{
          'client_id': clientId,
          if (clientSecret.isNotEmpty) 'client_secret': clientSecret,
          'code': code,
          'code_verifier': verifier,
          'grant_type': 'authorization_code',
          'redirect_uri': redirectUri,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final data = response.data;
      if (data == null || data['access_token'] == null) {
        return null;
      }
      final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
      final grantedScopeRaw = data['scope'] as String?;
      final grantedScopes =
          grantedScopeRaw != null && grantedScopeRaw.isNotEmpty
          ? grantedScopeRaw
                .split(RegExp(r'\s+'))
                .where((s) => s.isNotEmpty)
                .toList()
          : scopes;
      return AuthTokens(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String?,
        idToken: data['id_token'] as String?,
        expiresAt: DateTime.now().toUtc().add(Duration(seconds: expiresIn)),
        scopes: grantedScopes,
      );
    } finally {
      await server.close(force: true);
    }
  }

  Future<AuthTokens?> refreshToken({
    required String clientId,
    required String clientSecret,
    required String refreshToken,
    List<String> scopes = const <String>[],
  }) async {
    if (clientId.trim().isEmpty || refreshToken.trim().isEmpty) return null;

    final response = await _dio.post<Map<String, dynamic>>(
      _tokenEndpoint,
      data: <String, String>{
        'client_id': clientId,
        if (clientSecret.isNotEmpty) 'client_secret': clientSecret,
        'refresh_token': refreshToken,
        'grant_type': 'refresh_token',
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final data = response.data;
    if (data == null || data['access_token'] == null) return null;
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
    return AuthTokens(
      accessToken: data['access_token'] as String,
      refreshToken: (data['refresh_token'] as String?) ?? refreshToken,
      idToken: data['id_token'] as String?,
      expiresAt: DateTime.now().toUtc().add(Duration(seconds: expiresIn)),
      scopes: scopes,
    );
  }

  Future<String?> _awaitCallbackCode(
    HttpServer server, {
    required String expectedState,
  }) async {
    await for (final request in server) {
      if (request.uri.path != '/callback') {
        request.response
          ..statusCode = HttpStatus.notFound
          ..write('Not found');
        await request.response.close();
        continue;
      }

      final params = request.uri.queryParameters;
      final error = params['error'];
      final returnedState = params['state'];
      final code = params['code'];

      final ok =
          error == null && returnedState == expectedState && code != null;
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.html
        ..write(
          ok
              ? '<html><body style="font-family:sans-serif;padding:32px">'
                    '<h2>Authorization complete</h2>'
                    '<p>You can close this window and return to Bookmark Manager.</p>'
                    '</body></html>'
              : '<html><body style="font-family:sans-serif;padding:32px">'
                    '<h2>Authorization canceled</h2>'
                    '<p>You can close this window and return to Bookmark Manager.</p>'
                    '</body></html>',
        );
      await request.response.close();
      return ok ? code : null;
    }
    return null;
  }

  String _randomUrlSafe(int length) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '').substring(0, length);
  }
}
