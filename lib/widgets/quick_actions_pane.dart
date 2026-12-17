import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/workspace_cleanup_service.dart';
import 'inactive_subscriptions_dialog.dart';
import 'merge_collections_dialog.dart';

class QuickActionsPane extends StatelessWidget {
  const QuickActionsPane({
    super.key,
    required this.section,
    this.onClose,
    this.onActionApplied,
  });

  final BookmarkSection section;
  final VoidCallback? onClose;
  final ValueChanged<int>? onActionApplied;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<BookmarkProvider>();

    final analysis = provider.analyzeCleanup(section);
    final selectedId = provider.selectedCollectionId(section);
    final selectedCol = selectedId == null
        ? null
        : provider
              .collectionsFor(section)
              .where((c) => c.id == selectedId)
              .firstOrNull;
    final isVirtualWatchLater =
        section == BookmarkSection.youtube &&
        provider.isVirtualWatchLaterSelected;
    final scopeLabel = isVirtualWatchLater
        ? l10n.quickActionsScopeCollection(l10n.watchLaterTitle)
        : (selectedCol == null
              ? l10n.quickActionsScopeAll
              : l10n.quickActionsScopeCollection(selectedCol.title));

    void runAction(CleanupActionId actionId) {
      final affected = provider.runCleanupAction(section, actionId);
      if (affected > 0) {
        onActionApplied?.call(affected);
      }
    }

    Future<void> openMergeDialog() async {
      final collections = provider.collectionsFor(section);
      if (collections.length < 2) return;
      final counts = <String, int>{
        for (final c in collections)
          c.id: provider.itemCountForCollection(c.id),
      };
      final result = await MergeCollectionsDialog.show(
        context,
        section: section,
        collections: collections,
        itemCounts: counts,
        initialTargetId: selectedId == BookmarkProvider.virtualWatchLaterId
            ? null
            : selectedId,
      );
      if (!context.mounted || result == null) return;
      final merged = provider.mergeCollections(
        section: section,
        sourceCollectionIds: result.sourceIds,
        targetCollectionId: result.targetId,
        deleteSources: result.deleteSources,
      );
      if (merged > 0) {
        onActionApplied?.call(merged);
      }
    }

    final availableForManualMerge = provider.collectionsFor(section).length;
    final isDemo = context.watch<UserSessionProvider>().user?.isDemo == true;

    Future<void> openInactiveSubsDialog() async {
      final removed = await InactiveSubscriptionsDialog.show(
        context,
        isDemo: isDemo,
      );
      if (!context.mounted || removed == null || removed <= 0) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.inactiveSubsDoneSnack(removed))),
        );
    }

    final cards = _buildActionSpecs(
      l10n,
      analysis,
      availableForManualMerge: availableForManualMerge,
      onManualMerge: openMergeDialog,
      onInactiveSubs: openInactiveSubsDialog,
    );

    final headerSection = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.auto_fix_high_rounded,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.quickActionsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClose,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              _InfoPill(
                label: scopeLabel,
                backgroundColor: colorScheme.surfaceContainerHighest,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              _InfoPill(
                label: analysis.totalActionableCount == 0
                    ? l10n.quickActionsAllClean
                    : l10n.quickActionsIssuesFound(
                        analysis.totalActionableCount,
                      ),
                backgroundColor: analysis.totalActionableCount == 0
                    ? colorScheme.secondaryContainer
                    : colorScheme.tertiaryContainer,
                foregroundColor: analysis.totalActionableCount == 0
                    ? colorScheme.onSecondaryContainer
                    : colorScheme.onTertiaryContainer,
              ),
            ],
          ),
        ),
        const Divider(height: 12, indent: 12, endIndent: 12),
      ],
    );

    final footerNote = Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Material(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.info_outline,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.quickActionsStagedNote,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 280) {
          return ListView(
            padding: const EdgeInsets.only(bottom: 12),
            children: <Widget>[
              headerSection,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: <Widget>[
                    for (final spec in cards)
                      _QuickActionCard(
                        spec: spec,
                        onSelectItems: spec.matchingItemIds.isNotEmpty
                            ? () => provider.selectItemsByIds(
                                spec.matchingItemIds,
                              )
                            : null,
                        onRun: spec.customOnRun ?? () => runAction(spec.id!),
                      ),
                    footerNote,
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            headerSection,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                children: <Widget>[
                  for (final spec in cards)
                    _QuickActionCard(
                      spec: spec,
                      onSelectItems: spec.matchingItemIds.isNotEmpty
                          ? () =>
                                provider.selectItemsByIds(spec.matchingItemIds)
                          : null,
                      onRun: spec.customOnRun ?? () => runAction(spec.id!),
                    ),
                  footerNote,
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<_QuickActionSpec> _buildActionSpecs(
    S l10n,
    CleanupAnalysis analysis, {
    required int availableForManualMerge,
    required VoidCallback onManualMerge,
    required VoidCallback onInactiveSubs,
  }) {
    if (section == BookmarkSection.youtube) {
      return <_QuickActionSpec>[
        _QuickActionSpec(
          id: CleanupActionId.removeUnavailableVideos,
          icon: Icons.video_call_outlined,
          title: l10n.actionUnavailableVideosTitle,
          description: l10n.actionUnavailableVideosDesc,
          count: analysis.unavailableVideoIds.length,
          matchingItemIds: analysis.unavailableVideoIds,
          isDestructiveAccent: true,
        ),
        _QuickActionSpec(
          icon: Icons.unsubscribe_outlined,
          title: l10n.actionInactiveSubsTitle,
          description: l10n.actionInactiveSubsDesc,
          count: 0,
          alwaysEnabled: true,
          customBadgeText: l10n.inactiveSubsBadgeDefault,
          customRunLabel: l10n.quickActionsScan,
          customOnRun: onInactiveSubs,
        ),
        _QuickActionSpec(
          id: CleanupActionId.removeDuplicateItems,
          icon: Icons.filter_none_rounded,
          title: l10n.actionDuplicateVideosTitle,
          description: l10n.actionDuplicateVideosDesc,
          count: analysis.duplicateItemIds.length,
          matchingItemIds: analysis.duplicateItemIds,
        ),
        _QuickActionSpec(
          id: CleanupActionId.removeEmptyCollections,
          icon: Icons.playlist_remove_rounded,
          title: l10n.actionEmptyPlaylistsTitle,
          description: l10n.actionEmptyPlaylistsDesc,
          count: analysis.emptyCollectionIds.length,
        ),
        _QuickActionSpec(
          id: CleanupActionId.mergeDuplicateCollections,
          icon: Icons.merge_rounded,
          title: l10n.actionMergePlaylistsTitle,
          description: l10n.actionMergePlaylistsDesc,
          count: analysis.duplicateCollectionsToRemoveCount,
        ),
        _QuickActionSpec(
          icon: Icons.call_merge_rounded,
          title: l10n.actionManualMergePlaylistsTitle,
          description: l10n.actionManualMergePlaylistsDesc,
          count: availableForManualMerge >= 2 ? availableForManualMerge : 0,
          customRunLabel: l10n.quickActionsChoose,
          customOnRun: onManualMerge,
        ),
        _QuickActionSpec(
          id: CleanupActionId.cleanTrackingUrls,
          icon: Icons.cleaning_services_outlined,
          title: l10n.actionCleanUrlsTitle,
          description: l10n.actionCleanUrlsDesc,
          count: analysis.cleanableUrls.length,
          matchingItemIds: analysis.cleanableUrls.keys.toList(),
        ),
        _QuickActionSpec(
          id: CleanupActionId.sortBySourceAndLock,
          icon: Icons.sort_by_alpha_rounded,
          title: l10n.actionSortByChannelTitle,
          description: l10n.actionSortByChannelDesc,
          count: analysis.sortableCollectionCount,
        ),
      ];
    }

    return <_QuickActionSpec>[
      _QuickActionSpec(
        id: CleanupActionId.removeDuplicateItems,
        icon: Icons.filter_none_rounded,
        title: l10n.actionDuplicateBookmarksTitle,
        description: l10n.actionDuplicateBookmarksDesc,
        count: analysis.duplicateItemIds.length,
        matchingItemIds: analysis.duplicateItemIds,
      ),
      _QuickActionSpec(
        id: CleanupActionId.cleanTrackingUrls,
        icon: Icons.cleaning_services_outlined,
        title: l10n.actionCleanUrlsTitle,
        description: l10n.actionCleanUrlsDesc,
        count: analysis.cleanableUrls.length,
        matchingItemIds: analysis.cleanableUrls.keys.toList(),
      ),
      _QuickActionSpec(
        id: CleanupActionId.upgradeHttpToHttps,
        icon: Icons.https_outlined,
        title: l10n.actionUpgradeHttpsTitle,
        description: l10n.actionUpgradeHttpsDesc,
        count: analysis.upgradableHttpUrls.length,
        matchingItemIds: analysis.upgradableHttpUrls.keys.toList(),
      ),
      _QuickActionSpec(
        id: CleanupActionId.removeEmptyCollections,
        icon: Icons.folder_delete_outlined,
        title: l10n.actionEmptyFoldersTitle,
        description: l10n.actionEmptyFoldersDesc,
        count: analysis.emptyCollectionIds.length,
      ),
      _QuickActionSpec(
        id: CleanupActionId.mergeDuplicateCollections,
        icon: Icons.merge_rounded,
        title: l10n.actionMergeFoldersTitle,
        description: l10n.actionMergeFoldersDesc,
        count: analysis.duplicateCollectionsToRemoveCount,
      ),
      _QuickActionSpec(
        icon: Icons.call_merge_rounded,
        title: l10n.actionManualMergeFoldersTitle,
        description: l10n.actionManualMergeFoldersDesc,
        count: availableForManualMerge >= 2 ? availableForManualMerge : 0,
        customRunLabel: l10n.quickActionsChoose,
        customOnRun: onManualMerge,
      ),
      _QuickActionSpec(
        id: CleanupActionId.sortBySourceAndLock,
        icon: Icons.sort_by_alpha_rounded,
        title: l10n.actionSortByDomainTitle,
        description: l10n.actionSortByDomainDesc,
        count: analysis.sortableCollectionCount,
      ),
    ];
  }
}

class _QuickActionSpec {
  const _QuickActionSpec({
    this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.count,
    this.matchingItemIds = const <String>[],
    this.isDestructiveAccent = false,
    this.alwaysEnabled = false,
    this.customBadgeText,
    this.customRunLabel,
    this.customOnRun,
  });

  final CleanupActionId? id;
  final IconData icon;
  final String title;
  final String description;
  final int count;
  final List<String> matchingItemIds;
  final bool isDestructiveAccent;
  final bool alwaysEnabled;
  final String? customBadgeText;
  final String? customRunLabel;
  final VoidCallback? customOnRun;
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.spec,
    required this.onRun,
    this.onSelectItems,
  });

  final _QuickActionSpec spec;
  final VoidCallback onRun;
  final VoidCallback? onSelectItems;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasMatches = spec.count > 0;
    final canRun = spec.alwaysEnabled || hasMatches;
    final badgeText =
        spec.customBadgeText ?? (hasMatches ? '${spec.count}' : '✓');

    final badgeBg = !hasMatches
        ? colorScheme.surfaceContainerHighest
        : (spec.isDestructiveAccent
              ? colorScheme.errorContainer
              : colorScheme.primaryContainer);
    final badgeFg = !hasMatches
        ? colorScheme.onSurfaceVariant
        : (spec.isDestructiveAccent
              ? colorScheme.onErrorContainer
              : colorScheme.onPrimaryContainer);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.brightness == Brightness.dark
            ? colorScheme.surfaceContainer
            : colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: hasMatches
                ? (spec.isDestructiveAccent
                      ? colorScheme.error.withValues(alpha: 0.45)
                      : colorScheme.primary.withValues(alpha: 0.35))
                : colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Material(
                    color: badgeBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(spec.icon, size: 18, color: badgeFg),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      spec.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: badgeBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        badgeText,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: badgeFg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                spec.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  if (hasMatches && onSelectItems != null)
                    TextButton(
                      onPressed: onSelectItems,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(l10n.quickActionsSelect),
                    ),
                  if (spec.isDestructiveAccent)
                    FilledButton(
                      onPressed: canRun ? onRun : null,
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(spec.customRunLabel ?? l10n.quickActionsRun),
                    )
                  else
                    FilledButton.tonal(
                      onPressed: canRun ? onRun : null,
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(spec.customRunLabel ?? l10n.quickActionsRun),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foregroundColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
