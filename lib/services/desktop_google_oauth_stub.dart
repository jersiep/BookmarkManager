import 'package:dio/dio.dart';

import '../models/auth_tokens.dart';

class DesktopGoogleOAuth {
  DesktopGoogleOAuth({Dio? dio});

  Future<AuthTokens?> signIn({
    required String clientId,
    required String clientSecret,
    required List<String> scopes,
  }) async {
    throw UnsupportedError('Desktop OAuth loopback is only available on IO.');
  }

  Future<AuthTokens?> refreshToken({
    required String clientId,
    required String clientSecret,
    required String refreshToken,
    List<String> scopes = const <String>[],
  }) async {
    return null;
  }
}
