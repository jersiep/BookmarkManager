import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../models/auth_tokens.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../services/account_capability_service.dart';
import '../services/auth_service.dart';
import '../services/demo_workspace_service.dart';
import '../services/security_service.dart';
import '../services/workspace_cache_service.dart';
import 'bookmark_provider.dart' show WorkspaceReconcileResult;

enum BackgroundSyncPhase {
  idle,
  refreshing,
  upToDate,
  updated,
  pendingConflict,
  failed,
}

class BackgroundSyncStatus {
  const BackgroundSyncStatus({
    required this.phase,
    this.progress,
    this.collectionsChanged = 0,
    this.itemsChanged = 0,
    this.errorMessage,
  });

  static const BackgroundSyncStatus idle = BackgroundSyncStatus(
    phase: BackgroundSyncPhase.idle,
  );

  final BackgroundSyncPhase phase;
  final StartupProgress? progress;
  final int collectionsChanged;
  final int itemsChanged;
  final String? errorMessage;

  int get totalChanges => collectionsChanged + itemsChanged;
}

class UserSessionProvider extends ChangeNotifier {
  UserSessionProvider({
    required AuthService authService,
    required AccountCapabilityService capabilityService,
    required SecurityService securityService,
    DemoWorkspaceService demoWorkspaceService = const DemoWorkspaceService(),
    WorkspaceCacheService? workspaceCacheService,
  }) : _authService = authService,
       _capabilityService = capabilityService,
       _securityService = securityService,
       _demoWorkspaceService = demoWorkspaceService,
       _workspaceCacheService = workspaceCacheService;

  final AuthService _authService;
  final AccountCapabilityService _capabilityService;
  final SecurityService _securityService;
  final DemoWorkspaceService _demoWorkspaceService;
  final WorkspaceCacheService? _workspaceCacheService;

  AuthUser? _user;
  bool _isInitializing = true;
  final ValueNotifier<StartupProgress?> _startupProgressNotifier =
      ValueNotifier<StartupProgress?>(null);
  final ValueNotifier<BackgroundSyncStatus> _backgroundSyncNotifier =
      ValueNotifier<BackgroundSyncStatus>(BackgroundSyncStatus.idle);
  int _refreshGeneration = 0;
  Timer? _bannerAutoHideTimer;
  CapabilityProbeResult? _pendingFreshSnapshot;
  bool _isSigningIn = false;
  bool _isCheckingCapabilities = false;
  String? _errorMessage;
  bool _missingOAuthConfig = false;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  ValueListenable<StartupProgress?> get startupProgressListenable =>
      _startupProgressNotifier;
  StartupProgress? get startupProgress => _startupProgressNotifier.value;
  StartupStage? get startupStage => _startupProgressNotifier.value?.stage;
  ValueListenable<BackgroundSyncStatus> get backgroundSyncListenable =>
      _backgroundSyncNotifier;
  BackgroundSyncStatus get backgroundSyncStatus =>
      _backgroundSyncNotifier.value;
  bool get isSigningIn => _isSigningIn;
  bool get isCheckingCapabilities => _isCheckingCapabilities;
  String? get errorMessage => _errorMessage;
  bool get missingOAuthConfig => _missingOAuthConfig;

  Future<CapabilityProbeResult?> initializeSession() async {
    _isInitializing = true;
    _startupProgressNotifier.value = const StartupProgress(
      stage: StartupStage.restoringSession,
    );
    notifyListeners();
    try {
      final restored = await _authService.restoreSession();
      if (restored == null) {
        _user = null;
        return null;
      }

      if (restored.isDemo) {
        _user = restored;
        final demo = _demoWorkspaceService.buildDemoWorkspace(
          includeYouTube: restored.youtubeEnabled,
          includeChrome: restored.chromeEnabled,
        );
        return CapabilityProbeResult(
          user: restored,
          collections: demo.collections,
          items: demo.items,
        );
      }

      final cacheService = _workspaceCacheService;
      if (cacheService != null) {
        final cached = await cacheService.load(restored);
        if (cached != null) {
          _user = restored;
          return CapabilityProbeResult(
            user: restored,
            collections: cached.collections,
            items: cached.items,
            fromCache: true,
          );
        }
      }

      final result = await _capabilityService.probeAndLoad(
        restored,
        onProgress: (progress) {
          _startupProgressNotifier.value = progress;
        },
      );
      _user = result.user;
      await _securityService.saveUser(result.user);
      await _saveCacheResult(result);
      return result;
    } catch (e) {
      _user = null;
      _errorMessage = e.toString();
      return null;
    } finally {
      _isInitializing = false;
      _startupProgressNotifier.value = null;
      notifyListeners();
    }
  }

  Future<void> refreshInBackground({
    required WorkspaceReconcileResult Function(CapabilityProbeResult fresh)
    onFreshData,
  }) async {
    final startUser = _user;
    if (startUser == null || startUser.isDemo) return;

    _bannerAutoHideTimer?.cancel();
    _pendingFreshSnapshot = null;
    final generation = ++_refreshGeneration;

    _backgroundSyncNotifier.value = const BackgroundSyncStatus(
      phase: BackgroundSyncPhase.refreshing,
      progress: StartupProgress(stage: StartupStage.loadingYouTube),
    );

    try {
      final fresh = await _capabilityService.probeAndLoad(
        startUser,
        onProgress: (progress) {
          if (generation != _refreshGeneration) return;
          _backgroundSyncNotifier.value = BackgroundSyncStatus(
            phase: BackgroundSyncPhase.refreshing,
            progress: progress,
          );
        },
      );
      if (generation != _refreshGeneration) return;

      if (fresh.loadError != null) throw fresh.loadError!;
      final currentUser = _user;
      final capabilityChanged =
          currentUser == null ||
          currentUser.youtubeEnabled != fresh.user.youtubeEnabled ||
          currentUser.chromeEnabled != fresh.user.chromeEnabled ||
          currentUser.chromeAccessDenied != fresh.user.chromeAccessDenied ||
          currentUser.youtubeChannelTitle != fresh.user.youtubeChannelTitle ||
          currentUser.chromeProfilePath != fresh.user.chromeProfilePath ||
          currentUser.chromeProfileLabel != fresh.user.chromeProfileLabel ||
          currentUser.chromeDiagnostic != fresh.user.chromeDiagnostic ||
          currentUser.youtubeDiagnostic != fresh.user.youtubeDiagnostic;

      _user = fresh.user;
      await _securityService.saveUser(fresh.user);
      if (generation != _refreshGeneration) return;
      if (capabilityChanged) {
        notifyListeners();
      }

      unawaited(_saveCacheResult(fresh));

      final outcome = onFreshData(fresh);
      if (outcome.hasDeferredConflict) {
        _pendingFreshSnapshot = fresh;
        _backgroundSyncNotifier.value = BackgroundSyncStatus(
          phase: BackgroundSyncPhase.pendingConflict,
          collectionsChanged: outcome.collectionsChanged,
          itemsChanged: outcome.itemsChanged,
        );
      } else if (outcome.hasChanges) {
        _backgroundSyncNotifier.value = BackgroundSyncStatus(
          phase: BackgroundSyncPhase.updated,
          collectionsChanged: outcome.collectionsChanged,
          itemsChanged: outcome.itemsChanged,
        );
        _scheduleBannerAutoHide(const Duration(milliseconds: 3500), generation);
      } else {
        _backgroundSyncNotifier.value = const BackgroundSyncStatus(
          phase: BackgroundSyncPhase.upToDate,
        );
        _scheduleBannerAutoHide(const Duration(seconds: 3), generation);
      }
    } catch (e) {
      if (generation != _refreshGeneration) return;
      _backgroundSyncNotifier.value = BackgroundSyncStatus(
        phase: BackgroundSyncPhase.failed,
        errorMessage: e.toString(),
      );
      _scheduleBannerAutoHide(const Duration(seconds: 6), generation);
    }
  }

  void applyPendingFreshSnapshot(
    WorkspaceReconcileResult Function(
      CapabilityProbeResult fresh, {
      bool forceOverwritePending,
    })
    onApply,
  ) {
    final fresh = _pendingFreshSnapshot;
    if (fresh == null) {
      dismissBackgroundSyncBanner();
      return;
    }
    _pendingFreshSnapshot = null;
    final generation = _refreshGeneration;
    final outcome = onApply(fresh, forceOverwritePending: true);
    unawaited(_saveCacheResult(fresh));
    _backgroundSyncNotifier.value = BackgroundSyncStatus(
      phase: BackgroundSyncPhase.updated,
      collectionsChanged: outcome.collectionsChanged,
      itemsChanged: outcome.itemsChanged,
    );
    _scheduleBannerAutoHide(const Duration(milliseconds: 3500), generation);
  }

  void dismissBackgroundSyncBanner() {
    _bannerAutoHideTimer?.cancel();
    _pendingFreshSnapshot = null;
    if (_backgroundSyncNotifier.value.phase != BackgroundSyncPhase.idle) {
      _backgroundSyncNotifier.value = BackgroundSyncStatus.idle;
    }
  }

  Future<void> persistWorkspaceCache({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
  }) async {
    _refreshGeneration++;
    dismissBackgroundSyncBanner();
    final current = _user;
    final cacheService = _workspaceCacheService;
    if (current == null || current.isDemo || cacheService == null) return;
    await cacheService.save(
      CachedWorkspaceSnapshot(
        user: current,
        collections: collections,
        items: items,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  void _scheduleBannerAutoHide(Duration duration, int generation) {
    _bannerAutoHideTimer?.cancel();
    _bannerAutoHideTimer = Timer(duration, () {
      if (generation != _refreshGeneration) return;
      if (_backgroundSyncNotifier.value.phase != BackgroundSyncPhase.idle) {
        _backgroundSyncNotifier.value = BackgroundSyncStatus.idle;
      }
    });
  }

  Future<void> _saveCacheResult(CapabilityProbeResult result) async {
    final cacheService = _workspaceCacheService;
    if (cacheService == null || result.user.isDemo || result.loadError != null) {
      return;
    }
    await cacheService.save(
      CachedWorkspaceSnapshot(
        user: result.user,
        collections: result.collections,
        items: result.items,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  void dispose() {
    _refreshGeneration++;
    _bannerAutoHideTimer?.cancel();
    _startupProgressNotifier.dispose();
    _backgroundSyncNotifier.dispose();
    super.dispose();
  }

  Future<CapabilityProbeResult?> signInWithGoogle() async {
    _isSigningIn = true;
    _errorMessage = null;
    _missingOAuthConfig = false;
    _startupProgressNotifier.value = null;
    notifyListeners();
    try {
      final signInResult = await _authService.signInWithGoogle();
      if (signInResult == null) {
        return null;
      }

      _refreshGeneration++;
      dismissBackgroundSyncBanner();
      _startupProgressNotifier.value = const StartupProgress(
        stage: StartupStage.loadingYouTube,
      );
      final probed = await _capabilityService.probeAndLoad(
        signInResult.user,
        onProgress: (progress) {
          _startupProgressNotifier.value = progress;
        },
      );
      _user = probed.user;
      await _securityService.saveUser(probed.user);
      await _saveCacheResult(probed);
      return probed;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _missingOAuthConfig = e.isMissingConfig;
      return null;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isSigningIn = false;
      _startupProgressNotifier.value = null;
      notifyListeners();
    }
  }

  Future<CapabilityProbeResult> signInDemo({
    required bool hasYouTube,
    required bool hasChrome,
  }) async {
    _errorMessage = null;
    _missingOAuthConfig = false;
    final demoUser = AuthUser(
      id: 'demo_user',
      email: 'demo@bookmark.manager',
      displayName: 'Demo Account',
      isDemo: true,
      youtubeEnabled: hasYouTube,
      chromeEnabled: hasChrome,
      youtubeChannelTitle: hasYouTube ? 'Demo Channel' : null,
      chromeProfileLabel: hasChrome ? 'Demo Chrome Profile' : null,
      lastCheckedAt: DateTime.now().toUtc(),
    );

    await _securityService.saveTokens(
      const AuthTokens(accessToken: 'demo_token'),
    );
    await _securityService.saveUser(demoUser);
    _user = demoUser;
    notifyListeners();

    final workspace = _demoWorkspaceService.buildDemoWorkspace(
      includeYouTube: hasYouTube,
      includeChrome: hasChrome,
    );
    return CapabilityProbeResult(
      user: demoUser,
      collections: workspace.collections,
      items: workspace.items,
    );
  }

  Future<void> recheckCapabilities({
    required WorkspaceReconcileResult Function(CapabilityProbeResult fresh)
    onFreshData,
  }) async {
    _isCheckingCapabilities = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await refreshInBackground(onFreshData: onFreshData);
    } finally {
      _isCheckingCapabilities = false;
      notifyListeners();
    }
  }

  Future<void> enableChromeSection({
    String? profilePath,
    String? profileLabel,
  }) async {
    final current = _user;
    if (current == null) return;
    _refreshGeneration++;
    dismissBackgroundSyncBanner();
    final updated = current.copyWith(
      chromeEnabled: true,
      chromeAccessDenied: false,
      clearChromeDiagnostic: true,
      chromeProfilePath: profilePath ?? current.chromeProfilePath,
      chromeProfileLabel: profileLabel ?? current.chromeProfileLabel,
      lastCheckedAt: DateTime.now().toUtc(),
    );
    _user = updated;
    await _securityService.saveUser(updated);
    notifyListeners();
  }

  Future<void> enableYouTubeSection({String? channelTitle}) async {
    final current = _user;
    if (current == null) return;
    final updated = current.copyWith(
      youtubeEnabled: true,
      youtubeChannelTitle: channelTitle ?? current.youtubeChannelTitle,
      lastCheckedAt: DateTime.now().toUtc(),
    );
    _user = updated;
    await _securityService.saveUser(updated);
    notifyListeners();
  }

  Future<void> signOut() async {
    final previousUser = _user;
    _refreshGeneration++;
    dismissBackgroundSyncBanner();
    await _authService.signOut();
    if (previousUser != null && !previousUser.isDemo) {
      await _workspaceCacheService?.clear(previousUser.id);
    }
    _user = null;
    _errorMessage = null;
    _missingOAuthConfig = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && !_missingOAuthConfig) return;
    _errorMessage = null;
    _missingOAuthConfig = false;
    notifyListeners();
  }
}

typedef WorkspaceSeedData = ({
  List<BookmarkCollection> collections,
  List<BookmarkItem> items,
});
