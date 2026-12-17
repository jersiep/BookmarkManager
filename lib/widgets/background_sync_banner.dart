import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/account_capability_service.dart';

class BackgroundSyncBanner extends StatelessWidget {
  const BackgroundSyncBanner({super.key});

  String _formatRefreshingMessage(S l10n, StartupProgress? progress) {
    final stage = progress?.stage;
    final detail = progress?.detail;

    if (stage == StartupStage.loadingYouTube &&
        detail != null &&
        progress?.total != null &&
        progress!.total! > 0) {
      return l10n.bgSyncRefreshingDetail(
        l10n.startupImportingVideos(
          detail,
          progress.itemsLoaded,
          progress.total!,
          progress.playlistsTotal ?? 0,
        ),
      );
    }
    if (stage == StartupStage.loadingYouTube &&
        detail != null &&
        progress?.completed != null &&
        progress?.total != null) {
      return l10n.bgSyncRefreshingDetail(
        l10n.startupImportingPlaylistStart(
          detail,
          progress!.completed!,
          progress.total!,
        ),
      );
    }
    if (stage == StartupStage.loadingChrome && detail != null) {
      final chromeDetail = progress!.itemsLoaded > 0
          ? l10n.startupImportedChromeCount(detail, progress.itemsLoaded)
          : l10n.startupImportingChromeProfile(detail);
      return l10n.bgSyncRefreshingDetail(chromeDetail);
    }
    if (stage == StartupStage.loadingChrome) {
      return l10n.startupLoadingChrome;
    }
    if (stage == StartupStage.loadingYouTube) {
      return l10n.bgSyncRefreshingDetail(l10n.startupLoadingYouTube);
    }
    return l10n.bgSyncRefreshing;
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<UserSessionProvider>();

    return ValueListenableBuilder<BackgroundSyncStatus>(
      valueListenable: session.backgroundSyncListenable,
      builder: (context, status, _) {
        if (status.phase == BackgroundSyncPhase.idle) {
          return const SizedBox.shrink();
        }

        final l10n = S.of(context);
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        late final Widget leading;
        late final String text;
        Widget? actionButton;
        bool showDismiss = true;

        switch (status.phase) {
          case BackgroundSyncPhase.idle:
            return const SizedBox.shrink();
          case BackgroundSyncPhase.refreshing:
            leading = SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.primary,
              ),
            );
            text = _formatRefreshingMessage(l10n, status.progress);
            showDismiss = false;
          case BackgroundSyncPhase.upToDate:
            leading = Icon(
              Icons.check_circle_outline,
              size: 16,
              color: colorScheme.primary,
            );
            text = l10n.bgSyncUpToDate;
          case BackgroundSyncPhase.updated:
            leading = Icon(
              Icons.cloud_done_outlined,
              size: 16,
              color: colorScheme.primary,
            );
            text = l10n.bgSyncUpdated(status.totalChanges);
          case BackgroundSyncPhase.pendingConflict:
            leading = Icon(
              Icons.info_outline,
              size: 16,
              color: colorScheme.tertiary,
            );
            text = l10n.bgSyncPendingConflict;
            actionButton = TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () {
                final bookmarks = context.read<BookmarkProvider>();
                session.applyPendingFreshSnapshot(
                  bookmarks.reconcileFreshSnapshot,
                );
              },
              child: Text(l10n.bgSyncApplyFresh),
            );
          case BackgroundSyncPhase.failed:
            leading = Icon(
              Icons.warning_amber_rounded,
              size: 16,
              color: colorScheme.error,
            );
            text = l10n.bgSyncFailed;
            actionButton = TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () {
                final bookmarks = context.read<BookmarkProvider>();
                unawaited(
                  session.refreshInBackground(
                    onFreshData: bookmarks.reconcileFreshSnapshot,
                  ),
                );
              },
              child: Text(l10n.bgSyncRetry),
            );
        }

        return Material(
          color: colorScheme.surfaceContainerHigh,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (status.phase == BackgroundSyncPhase.refreshing)
                LinearProgressIndicator(
                  minHeight: 2.5,
                  value: status.progress?.fraction,
                )
              else
                Divider(
                  height: 1,
                  thickness: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                child: Row(
                  children: <Widget>[
                    leading,
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (actionButton != null) ...<Widget>[
                      const SizedBox(width: 6),
                      actionButton,
                    ],
                    if (showDismiss)
                      IconButton(
                        tooltip: l10n.bgSyncDismiss,
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: session.dismissBackgroundSyncBanner,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
