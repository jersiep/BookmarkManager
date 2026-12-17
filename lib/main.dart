import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/dio_api.dart';
import 'api/youtube_api.dart';
import 'generated/l10n.dart';
import 'providers/bookmark_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/user_session_provider.dart';
import 'router/app_router.dart';
import 'services/account_capability_service.dart';
import 'services/auth_service.dart';
import 'services/security_service.dart';
import 'services/window_bounds_service.dart';
import 'services/workspace_cache_service.dart';
import 'theme/app_theme.dart';
import 'utils/env_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final windowBoundsService = WindowBoundsService();
  await windowBoundsService.restoreAndTrack(prefs: prefs);

  final envConfig = await EnvConfig.load();
  final securityService = SecurityService();
  final authService = GoogleAuthService(
    securityService: securityService,
    envConfig: envConfig,
  );
  final dioApi = DioApi(
    securityService: securityService,
    authService: authService,
  );
  final youtubeApi = YouTubeApi(dio: dioApi.dio);
  final capabilityService = AccountCapabilityService(youtubeApi: youtubeApi);

  final settingsProvider = SettingsProvider(prefs: prefs);
  await settingsProvider.initialize();

  await S.load(
    settingsProvider.locale ??
        WidgetsBinding.instance.platformDispatcher.locale,
  );

  final userSessionProvider = UserSessionProvider(
    authService: authService,
    capabilityService: capabilityService,
    securityService: securityService,
    workspaceCacheService: WorkspaceCacheService(),
  );
  final bookmarkProvider = BookmarkProvider(youtubeApi: youtubeApi);

  runApp(
    BookmarkManagerApp(
      settingsProvider: settingsProvider,
      userSessionProvider: userSessionProvider,
      bookmarkProvider: bookmarkProvider,
      youtubeApi: youtubeApi,
      windowBoundsService: windowBoundsService,
      autoInitializeSession: true,
    ),
  );
}

class BookmarkManagerApp extends StatefulWidget {
  const BookmarkManagerApp({
    super.key,
    required this.settingsProvider,
    required this.userSessionProvider,
    required this.bookmarkProvider,
    required this.youtubeApi,
    this.windowBoundsService,
    this.autoInitializeSession = false,
  });

  final SettingsProvider settingsProvider;
  final UserSessionProvider userSessionProvider;
  final BookmarkProvider bookmarkProvider;
  final YouTubeApi youtubeApi;
  final WindowBoundsService? windowBoundsService;
  final bool autoInitializeSession;

  @override
  State<BookmarkManagerApp> createState() => _BookmarkManagerAppState();
}

class _BookmarkManagerAppState extends State<BookmarkManagerApp> {
  late final GoRouter _router;
  AppLifecycleListener? _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(widget.userSessionProvider);
    final boundsService = widget.windowBoundsService;
    if (boundsService != null) {
      _lifecycleListener = AppLifecycleListener(
        onPause: () => unawaited(boundsService.saveNow()),
        onHide: () => unawaited(boundsService.saveNow()),
        onDetach: () => unawaited(boundsService.saveNow()),
      );
    }
    if (widget.autoInitializeSession) {
      unawaited(_runStartupInitialization());
    }
  }

  Future<void> _runStartupInitialization() async {
    final initialSeed = await widget.userSessionProvider.initializeSession();
    if (!mounted || initialSeed == null) return;
    widget.bookmarkProvider.applyCapabilityResult(initialSeed);
    if (initialSeed.fromCache) {
      unawaited(
        widget.userSessionProvider.refreshInBackground(
          onFreshData: widget.bookmarkProvider.reconcileFreshSnapshot,
        ),
      );
    }
  }

  @override
  void dispose() {
    _lifecycleListener?.dispose();
    widget.windowBoundsService?.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<YouTubeApi>.value(value: widget.youtubeApi),
        ChangeNotifierProvider<SettingsProvider>.value(
          value: widget.settingsProvider,
        ),
        ChangeNotifierProvider<UserSessionProvider>.value(
          value: widget.userSessionProvider,
        ),
        ChangeNotifierProvider<BookmarkProvider>.value(
          value: widget.bookmarkProvider,
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp.router(
          onGenerateTitle: (context) => S.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _router,
        ),
      ),
    );
  }
}
