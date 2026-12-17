import 'package:dio/dio.dart';

import '../services/auth_service.dart';
import '../services/security_service.dart';

class DioApi {
  DioApi({
    required SecurityService securityService,
    AuthService? authService,
    Dio? dio,
  }) : _securityService = securityService,
       _authService = authService,
       dio = dio ?? Dio() {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final tokens = await _securityService.readTokens();
          if (tokens != null && tokens.accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final auth = _authService;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (error.response?.statusCode == 401 &&
              auth != null &&
              !alreadyRetried) {
            final refreshed = await auth.refreshTokenIfNeeded();
            if (refreshed != null) {
              final opts = error.requestOptions;
              opts.extra['retried'] = true;
              opts.headers['Authorization'] = 'Bearer ${refreshed.accessToken}';
              try {
                final retryResponse = await this.dio.fetch<dynamic>(opts);
                handler.resolve(retryResponse);
                return;
              } on DioException catch (retryError) {
                handler.next(retryError);
                return;
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final SecurityService _securityService;
  final AuthService? _authService;
  final Dio dio;
}
