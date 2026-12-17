import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/account_capability_service.dart';
import 'startup_loading_screen.dart';

enum _DemoPreset { both, youtubeOnly, chromeOnly }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  _DemoPreset _demoPreset = _DemoPreset.both;

  Future<void> _handleGoogleSignIn() async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    final result = await session.signInWithGoogle();
    if (!mounted || result == null) return;
    bookmarks.applyCapabilityResult(result);
  }

  Future<void> _handleDemoAccess() async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    final hasYouTube =
        _demoPreset == _DemoPreset.both ||
        _demoPreset == _DemoPreset.youtubeOnly;
    final hasChrome =
        _demoPreset == _DemoPreset.both ||
        _demoPreset == _DemoPreset.chromeOnly;

    final result = await session.signInDemo(
      hasYouTube: hasYouTube,
      hasChrome: hasChrome,
    );
    if (!mounted) return;
    bookmarks.applyCapabilityResult(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final session = context.watch<UserSessionProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/images/app_icon.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Flexible(
                            child: Text(
                              l10n.appTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.loginSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: colorScheme.secondaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.loginCapabilitiesHint,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: session.isSigningIn
                            ? null
                            : _handleGoogleSignIn,
                        icon: session.isSigningIn
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: colorScheme.primary,
                                ),
                              )
                            : const Icon(Icons.login),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            session.isSigningIn
                                ? l10n.signingInProgress
                                : l10n.signInWithGoogle,
                          ),
                        ),
                      ),
                      if (session.isSigningIn) ...<Widget>[
                        const SizedBox(height: 12),
                        ValueListenableBuilder<StartupProgress?>(
                          valueListenable: session.startupProgressListenable,
                          builder: (context, progress, _) {
                            final stageText = switch (progress?.stage) {
                              StartupStage.loadingYouTube =>
                                l10n.startupLoadingYouTube,
                              StartupStage.loadingChrome =>
                                l10n.startupLoadingChrome,
                              StartupStage.restoringSession || null =>
                                l10n.signingInProgress,
                            };
                            final detailText =
                                StartupLoadingScreen.formatProgressDetail(
                                  l10n,
                                  progress,
                                );
                            return Material(
                              color: colorScheme.surfaceContainerHighest,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        minHeight: 6,
                                        value: progress?.fraction,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      stageText,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onSurface,
                                          ),
                                    ),
                                    if (detailText != null) ...<Widget>[
                                      const SizedBox(height: 4),
                                      Text(
                                        detailText,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      if (session.errorMessage != null) ...<Widget>[
                        const SizedBox(height: 12),
                        Material(
                          color: colorScheme.errorContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              session.missingOAuthConfig
                                  ? '${l10n.oauthConfigMissing}\n(${session.errorMessage})'
                                  : session.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const Divider(height: 32),
                      Text(
                        l10n.demoSectionTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.demoSectionSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          ChoiceChip(
                            label: Text(l10n.demoPresetBoth),
                            selected: _demoPreset == _DemoPreset.both,
                            onSelected: (_) =>
                                setState(() => _demoPreset = _DemoPreset.both),
                          ),
                          ChoiceChip(
                            label: Text(l10n.demoPresetYouTubeOnly),
                            selected: _demoPreset == _DemoPreset.youtubeOnly,
                            onSelected: (_) => setState(
                              () => _demoPreset = _DemoPreset.youtubeOnly,
                            ),
                          ),
                          ChoiceChip(
                            label: Text(l10n.demoPresetChromeOnly),
                            selected: _demoPreset == _DemoPreset.chromeOnly,
                            onSelected: (_) => setState(
                              () => _demoPreset = _DemoPreset.chromeOnly,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: session.isSigningIn
                            ? null
                            : _handleDemoAccess,
                        icon: const Icon(Icons.play_lesson_outlined),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(l10n.demoAccessButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
