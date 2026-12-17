import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:dio/dio.dart';
import 'package:bookmark_manager/models/auth_tokens.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/providers/user_session_provider.dart';
import 'package:bookmark_manager/services/account_capability_service.dart';
import 'package:bookmark_manager/services/auth_service.dart';
import 'package:bookmark_manager/services/security_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.userToSignIn});

  AuthUser? userToSignIn;
  bool signedOut = false;

  @override
  Future<AuthTokens?> refreshTokenIfNeeded() async => null;

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthSignInResult?> signInWithGoogle() async {
    final user = userToSignIn;
    if (user == null) return null;
    return AuthSignInResult(
      user: user,
      tokens: const AuthTokens(accessToken: 'token_123'),
    );
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakeCapabilityService extends AccountCapabilityService {
  _FakeCapabilityService({
    required this.youtubeEnabled,
    required this.chromeEnabled,
  }) : super(youtubeApi: YouTubeApi());

  bool youtubeEnabled;
  bool chromeEnabled;

  @override
  Future<CapabilityProbeResult> probeAndLoad(AuthUser user) async {
    return CapabilityProbeResult(
      user: user.copyWith(
        youtubeEnabled: youtubeEnabled,
        chromeEnabled: chromeEnabled,
      ),
      collections: const <BookmarkCollection>[],
      items: const <BookmarkItem>[],
    );
  }
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  test('activates only sections present on signed-in Google account', () async {
    final auth = _FakeAuthService(
      userToSignIn: const AuthUser(
        id: 'u1',
        email: 'yt-only@example.com',
        displayName: 'YT Only User',
      ),
    );
    final caps = _FakeCapabilityService(
      youtubeEnabled: true,
      chromeEnabled: false,
    );
    final security = SecurityService();

    final provider = UserSessionProvider(
      authService: auth,
      capabilityService: caps,
      securityService: security,
    );

    final result = await provider.signInWithGoogle();
    expect(result, isNotNull);
    expect(provider.isAuthenticated, isTrue);
    expect(provider.user!.youtubeEnabled, isTrue);
    expect(provider.user!.chromeEnabled, isFalse);
    expect(provider.user!.hasSection(BookmarkSection.youtube), isTrue);
    expect(provider.user!.hasSection(BookmarkSection.chrome), isFalse);

    await provider.enableChromeSection(profileLabel: 'Manual Import');
    expect(provider.user!.chromeEnabled, isTrue);

    await provider.signOut();
    expect(auth.signedOut, isTrue);
    expect(provider.isAuthenticated, isFalse);
  });

  test('demo access sets exact capability presets without login', () async {
    final provider = UserSessionProvider(
      authService: _FakeAuthService(),
      capabilityService: _FakeCapabilityService(
        youtubeEnabled: false,
        chromeEnabled: false,
      ),
      securityService: SecurityService(),
    );

    final ytOnly = await provider.signInDemo(
      hasYouTube: true,
      hasChrome: false,
    );
    expect(provider.user!.isDemo, isTrue);
    expect(provider.user!.youtubeEnabled, isTrue);
    expect(provider.user!.chromeEnabled, isFalse);
    expect(
      ytOnly.collections.every((c) => c.section == BookmarkSection.youtube),
      isTrue,
    );

    final both = await provider.signInDemo(hasYouTube: true, hasChrome: true);
    expect(provider.user!.youtubeEnabled, isTrue);
    expect(provider.user!.chromeEnabled, isTrue);
    expect(
      both.collections.any((c) => c.section == BookmarkSection.chrome),
      isTrue,
    );
  });

  test('YouTubeApi extracts HTTP 403 error details and AuthUser serializes diagnostic', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 403,
                data: <String, dynamic>{
                  'error': <String, dynamic>{
                    'message':
                        'YouTube Data API v3 has not been used in project.',
                    'errors': <Map<String, dynamic>>[
                      <String, dynamic>{'reason': 'accessNotConfigured'},
                    ],
                  },
                },
              ),
            ),
          );
        },
      ),
    );

    final api = YouTubeApi(dio: dio);
    final status = await api.checkYouTubeAccount();
    expect(status.hasYouTube, isFalse);
    expect(status.diagnosticMessage, contains('HTTP 403'));
    expect(status.diagnosticMessage, contains('accessNotConfigured'));

    const user = AuthUser(
      id: 'u2',
      email: 'user@example.com',
      displayName: 'User',
      youtubeDiagnostic: 'HTTP 403: accessNotConfigured',
    );
    final roundTrip = AuthUser.fromMap(user.toMap());
    expect(roundTrip.youtubeDiagnostic, 'HTTP 403: accessNotConfigured');
    expect(
      roundTrip.copyWith(clearYouTubeDiagnostic: true).youtubeDiagnostic,
      isNull,
    );
  });
}
