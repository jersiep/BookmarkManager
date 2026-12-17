import 'package:bookmark_manager/api/dio_api.dart';
import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:dio/dio.dart';
import 'package:bookmark_manager/models/auth_tokens.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/providers/user_session_provider.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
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
  Future<AuthTokens?> refreshTokenIfNeeded() async => refreshed;

  AuthTokens? refreshed;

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
    this.progressEvents = const <StartupProgress>[],
  }) : super(youtubeApi: YouTubeApi());

  bool youtubeEnabled;
  bool chromeEnabled;
  final List<StartupProgress> progressEvents;
  Object? loadError;

  @override
  Future<CapabilityProbeResult> probeAndLoad(
    AuthUser user, {
    void Function(StartupProgress progress)? onProgress,
  }) async {
    for (final event in progressEvents) {
      onProgress?.call(event);
    }
    return CapabilityProbeResult(
      loadError: loadError,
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

  test('token refresh preserves a lost POST response on retry', () async {
    final auth = _FakeAuthService()
      ..refreshed = const AuthTokens(accessToken: 'refreshed');
    final dio = DioApi(securityService: SecurityService(), authService: auth).dio;
    var attempts = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          attempts++;
          handler.reject(
            DioException(
              requestOptions: options,
              type: attempts == 1
                  ? DioExceptionType.badResponse
                  : DioExceptionType.receiveTimeout,
              response: attempts == 1
                  ? Response<void>(requestOptions: options, statusCode: 401)
                  : null,
            ),
            true,
          );
        },
      ),
    );
    await expectLater(
      YouTubeApi(dio: dio).createPlaylist(title: 'Example'),
      throwsA(isA<DioException>().having(
        (e) => e.type, 'type', DioExceptionType.receiveTimeout,
      )),
    );
    expect(attempts, 2);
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

  test(
    'an incomplete recheck preserves the current workspace and account',
    () async {
      final caps = _FakeCapabilityService(
        youtubeEnabled: true,
        chromeEnabled: false,
      );
      final session = UserSessionProvider(
        authService: _FakeAuthService(
          userToSignIn: const AuthUser(
            id: 'u',
            email: 'u@example.com',
            displayName: 'User',
          ),
        ),
        capabilityService: caps,
        securityService: SecurityService(),
      );
      addTearDown(session.dispose);
      await session.signInWithGoogle();
      caps.youtubeEnabled = false;
      caps.loadError = StateError('offline');
      final bookmarks = BookmarkProvider(youtubeApi: YouTubeApi());
      bookmarks.createCollection(
        section: BookmarkSection.youtube,
        title: 'Draft',
      );
      await session.recheckCapabilities(
        onFreshData: bookmarks.reconcileFreshSnapshot,
      );
      expect(session.user!.youtubeEnabled, isTrue);
      expect(session.backgroundSyncStatus.phase, BackgroundSyncPhase.failed);
      expect(bookmarks.workingCollections.single.title, 'Draft');
    },
  );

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

  test('signInWithGoogle streams StartupProgress and resets it when done', () async {
    final auth = _FakeAuthService(
      userToSignIn: const AuthUser(
        id: 'u_prog',
        email: 'progress@example.com',
        displayName: 'Progress User',
      ),
    );
    final caps = _FakeCapabilityService(
      youtubeEnabled: true,
      chromeEnabled: false,
      progressEvents: const <StartupProgress>[
        StartupProgress(
          stage: StartupStage.loadingYouTube,
          detail: 'Liked Videos',
          completed: 2,
          total: 10,
          itemsLoaded: 50,
          playlistsDone: 1,
          playlistsTotal: 3,
        ),
        StartupProgress(
          stage: StartupStage.loadingChrome,
          detail: 'Default',
          completed: 1,
          total: 1,
          itemsLoaded: 12,
        ),
      ],
    );
    final provider = UserSessionProvider(
      authService: auth,
      capabilityService: caps,
      securityService: SecurityService(),
    );
    addTearDown(provider.dispose);

    final recorded = <StartupProgress?>[];
    void listener() => recorded.add(provider.startupProgress);
    provider.startupProgressListenable.addListener(listener);

    final result = await provider.signInWithGoogle();
    expect(result, isNotNull);
    expect(
      recorded.any((p) => p?.stage == StartupStage.loadingYouTube && p?.detail == 'Liked Videos'),
      isTrue,
    );
    expect(
      recorded.any((p) => p?.stage == StartupStage.loadingChrome && p?.detail == 'Default'),
      isTrue,
    );
    expect(provider.startupProgress, isNull);
    expect(provider.isSigningIn, isFalse);
  });
}
