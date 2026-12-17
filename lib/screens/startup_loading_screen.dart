import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../providers/user_session_provider.dart';
import '../services/account_capability_service.dart';

class StartupLoadingScreen extends StatelessWidget {
  const StartupLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final session = context.read<UserSessionProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: ValueListenableBuilder<StartupProgress?>(
                    valueListenable: session.startupProgressListenable,
                    builder: (context, progress, _) {
                      final stage = progress?.stage;
                      final stageText = switch (stage) {
                        StartupStage.loadingYouTube =>
                          l10n.startupLoadingYouTube,
                        StartupStage.loadingChrome => l10n.startupLoadingChrome,
                        StartupStage.restoringSession || null =>
                          l10n.startupRestoringSession,
                      };

                      String? detailText;
                      final detail = progress?.detail;
                      if (stage == StartupStage.loadingYouTube &&
                          detail != null &&
                          progress?.total != null &&
                          progress!.total! > 0) {
                        detailText = l10n.startupImportingVideos(
                          detail,
                          progress.itemsLoaded,
                          progress.total!,
                          progress.playlistsTotal ?? 0,
                        );
                      } else if (stage == StartupStage.loadingYouTube &&
                          detail != null &&
                          progress?.completed != null &&
                          progress?.total != null) {
                        detailText = l10n.startupImportingPlaylistStart(
                          detail,
                          progress!.completed!,
                          progress.total!,
                        );
                      } else if (stage == StartupStage.loadingChrome &&
                          detail != null) {
                        detailText = progress!.itemsLoaded > 0
                            ? l10n.startupImportedChromeCount(
                                detail,
                                progress.itemsLoaded,
                              )
                            : l10n.startupImportingChromeProfile(detail);
                      }

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/images/app_icon.png',
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.appTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: progress?.fraction,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            stageText,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 34),
                            child: detailText == null
                                ? const SizedBox.shrink()
                                : Text(
                                    detailText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                          ),
                        ],
                      );
                    },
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
