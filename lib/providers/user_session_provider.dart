import 'package:material_ui/material_ui.dart';

import '../models/auth_tokens.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../services/account_capability_service.dart';
import '../services/auth_service.dart';
import '../services/demo_workspace_service.dart';
import '../services/security_service.dart';

class UserSessionProvider extends ChangeNotifier {
  UserSessionProvider({
    required AuthService authService,
    required AccountCapabilityService capabilityService,
    required SecurityService securityService,
    DemoWorkspaceService demoWorkspaceService = const DemoWorkspaceService(),
  }) : _authService = authService,
       _capabilityService = capabilityService,
       _securityService = securityService,
       _demoWorkspaceService = demoWorkspaceService;

  final AuthService _authService;
  final AccountCapabilityService _capabilityService;
  final SecurityService _securityService;
  final DemoWorkspaceService _demoWorkspaceService;

  AuthUser? _user;
  bool _isInitializing = true;
  bool _isSigningIn = false;
  bool _isCheckingCapabilities = false;
  String? _errorMessage;
  bool _missingOAuthConfig = false;

  AuthUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isInitializing => _isInitializing;
  bool get isSigningIn => _isSigningIn;
  bool get isCheckingCapabilities => _isCheckingCapabilities;
  String? get errorMessage => _errorMessage;
  bool get missingOAuthConfig => _missingOAuthConfig;

  Future<CapabilityProbeResult?> initializeSession() async {
    _isInitializing = true;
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

      final result = await _capabilityService.probeAndLoad(restored);
      _user = result.user;
      await _securityService.saveUser(result.user);
      return result;
    } catch (e) {
      _user = null;
      _errorMessage = e.toString();
      return null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<CapabilityProbeResult?> signInWithGoogle() async {
    _isSigningIn = true;
    _errorMessage = null;
    _missingOAuthConfig = false;
    notifyListeners();
    try {
      final signInResult = await _authService.signInWithGoogle();
      if (signInResult == null) {
        return null;
      }

      final probed = await _capabilityService.probeAndLoad(signInResult.user);
      _user = probed.user;
      await _securityService.saveUser(probed.user);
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

  Future<CapabilityProbeResult?> recheckCapabilities() async {
    final current = _user;
    if (current == null || current.isDemo) return null;

    _isCheckingCapabilities = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _capabilityService.probeAndLoad(current);
      _user = result.user;
      await _securityService.saveUser(result.user);
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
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
    final updated = current.copyWith(
      chromeEnabled: true,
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
    await _authService.signOut();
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
