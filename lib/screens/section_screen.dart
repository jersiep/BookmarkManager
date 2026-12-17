import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_session_provider.dart';
import '../services/macos_access_service.dart';
import '../theme/app_theme.dart';
import '../widgets/bookmark_editor_dialog.dart';
import '../widgets/bookmark_list_pane.dart';
import '../widgets/collection_editor_dialog.dart';
import '../widgets/collection_pane.dart';
import '../widgets/disabled_section_view.dart';
import '../widgets/import_dialog.dart';
import '../widgets/move_items_dialog.dart';
import '../widgets/pending_changes_bar.dart';
import '../widgets/quick_actions_pane.dart';
import '../widgets/section_brand_icon.dart';

class SectionScreen extends StatefulWidget {
  const SectionScreen({super.key, required this.section});

  final BookmarkSection section;

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  bool _showQuickActions = true;
  double? _draggingCollectionPaneWidth;

  BookmarkSection get section => widget.section;

  Future<void> _recheckAccount(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    await session.recheckCapabilities(
      onFreshData: bookmarks.reconcileFreshSnapshot,
    );
  }

  Future<void> _switchAccount(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    final result = await session.signInWithGoogle();
    if (!context.mounted || result == null) return;
    bookmarks.applyCapabilityResult(result);
  }

  Future<void> _createCollection(BuildContext context) async {
    final provider = context.read<BookmarkProvider>();
    final existing = provider.collectionsFor(section);
    final result = await CollectionEditorDialog.show(
      context,
      section: section,
      availableParents: existing,
    );
    if (!context.mounted || result == null) return;
    provider.createCollection(
      section: section,
      title: result.title,
      description: result.description,
      parentId: result.parentId,
    );
  }

  Future<void> _editCollection(
    BuildContext context,
    BookmarkCollection collection,
  ) async {
    final provider = context.read<BookmarkProvider>();
    final result = await CollectionEditorDialog.show(
      context,
      section: section,
      availableParents: provider.validParentsFor(collection),
      existing: collection,
    );
    if (!context.mounted || result == null) return;
    provider.updateCollection(
      collectionId: collection.id,
      title: result.title,
      description: result.description,
      parentId: result.parentId,
      updateParentId: true,
    );
  }

  Future<void> _deleteCollection(
    BuildContext context,
    BookmarkCollection collection,
  ) async {
    final l10n = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDeleteCollectionBody(collection.title)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    context.read<BookmarkProvider>().deleteCollection(collection.id);
  }

  Future<void> _addItem(BuildContext context) async {
    final provider = context.read<BookmarkProvider>();
    var collections = provider.collectionsFor(section);
    if (collections.isEmpty) {
      final defaultCol = provider.createCollection(
        section: section,
        title: section == BookmarkSection.youtube
            ? 'Saved Videos'
            : 'Bookmarks Bar',
      );
      collections = <BookmarkCollection>[defaultCol];
    }
    if (!context.mounted) return;
    final selectedCol = provider.selectedCollectionId(section);
    final result = await BookmarkEditorDialog.show(
      context,
      section: section,
      collections: collections,
      initialCollectionId: selectedCol == BookmarkProvider.virtualWatchLaterId
          ? null
          : selectedCol,
    );
    if (!context.mounted || result == null) return;
    provider.addItem(
      section: section,
      collectionId: result.collectionId,
      title: result.title,
      url: result.url,
      subtitle: result.subtitle,
      thumbnailUrl: result.thumbnailUrl,
      notes: result.notes,
      tags: result.tags,
      addedAt: result.addedAt,
    );
  }

  Future<void> _editItem(BuildContext context, BookmarkItem item) async {
    final provider = context.read<BookmarkProvider>();
    final collections = provider.collectionsFor(section);
    final result = await BookmarkEditorDialog.show(
      context,
      section: section,
      collections: collections,
      existing: item,
    );
    if (!context.mounted || result == null) return;
    provider.updateItem(
      itemId: item.id,
      collectionId: result.collectionId,
      title: result.title,
      url: result.url,
      subtitle: result.subtitle,
      thumbnailUrl: result.thumbnailUrl,
      notes: result.notes,
      tags: result.tags,
      addedAt: result.addedAt,
    );
  }

  Future<void> _moveItems(BuildContext context, List<String> itemIds) async {
    final provider = context.read<BookmarkProvider>();
    final collections = provider.collectionsFor(section);
    if (collections.isEmpty) return;

    final targetId = await MoveItemsDialog.show(
      context,
      itemCount: itemIds.length,
      collections: collections,
    );
    if (!context.mounted || targetId == null) return;
    provider.moveItems(itemIds, targetId);
  }

  Future<void> _deleteItems(BuildContext context, List<String> itemIds) async {
    final l10n = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDeleteItemsBody(itemIds.length)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    context.read<BookmarkProvider>().deleteItems(itemIds);
  }

  Future<void> _reloadFromSource(BuildContext context) async {
    final l10n = S.of(context);
    final provider = context.read<BookmarkProvider>();
    final user = context.read<UserSessionProvider>().user;
    if (user == null) return;

    if (provider.hasPendingChangesFor(section)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.reloadConfirmTitle),
          content: Text(l10n.reloadConfirmBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.reloadFromSource),
            ),
          ],
        ),
      );
      if (!context.mounted || confirm != true) return;
    }

    try {
      await provider.reloadFromSource(user: user, section: section);
      if (context.mounted) {
        unawaited(
          context.read<UserSessionProvider>().persistWorkspaceCache(
            collections: provider.committedCollections,
            items: provider.committedItems,
          ),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.syncFailedError(error.toString()))),
      );
    }
  }

  Future<void> _saveAndSync(BuildContext context) async {
    final l10n = S.of(context);
    final provider = context.read<BookmarkProvider>();
    final session = context.read<UserSessionProvider>();
    final user = session.user;
    if (user == null) return;

    final before = provider.committedItems;
    try {
      final profile = section == BookmarkSection.chrome
          ? provider.pendingChromeProfile
          : null;
      await provider.saveAndSync(section, user: user);
      if (session.user?.id != user.id) return;
      if (profile != null && !user.isDemo) {
        await session.enableChromeSection(
          profilePath: profile.path,
          profileLabel: profile.label,
        );
      }
      if (!context.mounted) return;
      final savedToChromeProfile =
          section == BookmarkSection.chrome &&
          !user.isDemo &&
          (profile != null || (user.chromeProfilePath?.isNotEmpty ?? false));
      final message = savedToChromeProfile
          ? l10n.changesSavedChromeRestartHint
          : l10n.changesSavedSuccess;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: savedToChromeProfile
                ? const Duration(seconds: 7)
                : const Duration(seconds: 4),
            showCloseIcon: savedToChromeProfile,
          ),
        );
    } catch (_) {
      // PendingChangesBar displays the error for this section.
    } finally {
      // A failed YouTube save may still have committed part of the draft.
      if (session.user?.id == user.id &&
          !identical(before, provider.committedItems)) {
        unawaited(
          session.persistWorkspaceCache(
            collections: provider.committedCollections,
            items: provider.committedItems,
          ),
        );
      }
    }
  }

  void _cancelChanges(BuildContext context) {
    final l10n = S.of(context);
    context.read<BookmarkProvider>().cancelChanges(section);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.changesReverted)));
  }

  void _openCollectionsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => FractionallySizedBox(
        heightFactor: 0.78,
        child: CollectionPane(
          section: section,
          onCreateCollection: () => _createCollection(sheetCtx),
          onEditCollection: (col) => _editCollection(sheetCtx, col),
          onDeleteCollection: (col) => _deleteCollection(sheetCtx, col),
          onImport: () => ImportDialog.show(sheetCtx, section: section),
          onCollectionSelected: () => Navigator.of(sheetCtx).pop(),
        ),
      ),
    );
  }

  void _openQuickActionsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => FractionallySizedBox(
        heightFactor: 0.82,
        child: QuickActionsPane(
          section: section,
          onClose: () => Navigator.of(sheetCtx).pop(),
          onActionApplied: (count) => _notifyActionApplied(context, count),
        ),
      ),
    );
  }

  void _notifyActionApplied(BuildContext context, int count) {
    if (!context.mounted) return;
    final l10n = S.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.quickActionsDoneSnack(count))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final session = context.watch<UserSessionProvider>();
    final provider = context.watch<BookmarkProvider>();
    final user = session.user;
    final isEnabled = user?.hasSection(section) ?? false;
    final cleanupAnalysis = isEnabled ? provider.analyzeCleanup(section) : null;
    final availableBodyWidth = MediaQuery.sizeOf(context).width;
    final isThreePaneWindow =
        availableBodyWidth >= AppTheme.threePaneBreakpoint + 80;

    final title = section == BookmarkSection.youtube
        ? l10n.navYouTube
        : l10n.navChrome;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SectionBrandIcon(section: section, size: 24),
            const SizedBox(width: 10),
            Text(title),
            if (user?.isDemo == true) ...<Widget>[
              const SizedBox(width: 8),
              Chip(
                label: Text(l10n.demoBadge),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
        actions: <Widget>[
          if (isEnabled && cleanupAnalysis != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                tooltip: l10n.quickActionsToggleTooltip,
                icon: Badge(
                  isLabelVisible: cleanupAnalysis.totalActionableCount > 0,
                  label: Text('${cleanupAnalysis.totalActionableCount}'),
                  child: Icon(
                    _showQuickActions && isThreePaneWindow
                        ? Icons.auto_fix_high
                        : Icons.auto_fix_high_outlined,
                  ),
                ),
                onPressed: () {
                  if (isThreePaneWindow) {
                    setState(() => _showQuickActions = !_showQuickActions);
                  } else {
                    _openQuickActionsSheet(context);
                  }
                },
              ),
            ),
        ],
      ),
      body: !isEnabled
          ? DisabledSectionView(
              section: section,
              isChecking:
                  provider.isSyncing ||
                  session.isCheckingCapabilities ||
                  session.isSigningIn,
              onRecheck: () => _recheckAccount(context),
              onSwitchAccount:
                  section == BookmarkSection.youtube && user?.isDemo != true
                  ? () => _switchAccount(context)
                  : null,
              onImportChrome: section == BookmarkSection.chrome
                  ? () => ImportDialog.show(context, section: section)
                  : null,
              onChooseChromeFolder: section == BookmarkSection.chrome
                  ? () => ImportDialog.show(
                      context,
                      section: section,
                      autoPickFolder: true,
                    )
                  : null,
              showMacOSChromeAccess:
                  section == BookmarkSection.chrome &&
                  user?.isDemo != true &&
                  MacOSAccessService.isMacOS &&
                  (user?.chromeAccessDenied ?? false),
              diagnosticMessage: section == BookmarkSection.youtube
                  ? user?.youtubeDiagnostic
                  : user?.chromeDiagnostic,
            )
          : Column(
              children: <Widget>[
                if (provider.hasPendingChangesFor(section))
                  PendingChangesBar(
                    diff: provider.diffFor(section),
                    isSyncing: provider.isSyncing,
                    syncError: provider.syncErrorFor(section),
                    onSaveAndSync: () => _saveAndSync(context),
                    onCancel: () => _cancelChanges(context),
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isThreePane =
                          constraints.maxWidth >= AppTheme.threePaneBreakpoint;
                      final isWide =
                          constraints.maxWidth >= AppTheme.wideLayoutBreakpoint;
                      final colorScheme = Theme.of(context).colorScheme;
                      final paneShape = RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.paneRadius,
                        ),
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      );

                      final collectionPaneWidget = CollectionPane(
                        section: section,
                        onCreateCollection: () => _createCollection(context),
                        onEditCollection: (col) =>
                            _editCollection(context, col),
                        onDeleteCollection: (col) =>
                            _deleteCollection(context, col),
                        onImport: () =>
                            ImportDialog.show(context, section: section),
                      );

                      final listPane = BookmarkListPane(
                        section: section,
                        scrollableHeader: !isWide,
                        onAddItem: () => _addItem(context),
                        onEditItem: (item) => _editItem(context, item),
                        onMoveItems: (ids) => _moveItems(context, ids),
                        onDeleteItems: (ids) => _deleteItems(context, ids),
                        onReloadFromSource: () => _reloadFromSource(context),
                        onImportExport: () =>
                            ImportDialog.show(context, section: section),
                      );

                      final savedWidth = context.select<SettingsProvider, double?>(
                        (s) => s.collectionPaneWidth,
                      );

                      if (isWide) {
                        final rawMin = CollectionPane.computeMinHeaderWidth(
                          context,
                          section: section,
                          hasExpandable: provider.hasAnyExpandableCollections(
                            section,
                          ),
                          hasImport: true,
                        );
                        final availableWidth = math.max(
                          1.0,
                          constraints.maxWidth - AppTheme.paneOuterPadding * 2,
                        );
                        final showRight = isThreePane && _showQuickActions;
                        final reservedRightWidth = showRight
                            ? (300.0 + AppTheme.paneGap)
                            : 0.0;
                        final remainingAfterRight =
                            availableWidth - reservedRightWidth - 14.0;
                        final effectiveMin = math.min(
                          rawMin,
                          math.max(220.0, remainingAfterRight - 260.0),
                        );
                        final maxPaneWidth = math.max(
                          effectiveMin,
                          math.min(560.0, remainingAfterRight - 300.0),
                        );
                        final defaultWidth = math
                            .max(
                              effectiveMin,
                              showRight ? 292.0 : availableWidth * 0.36,
                            )
                            .clamp(effectiveMin, maxPaneWidth);
                        final paneWidth =
                            (_draggingCollectionPaneWidth ??
                                    savedWidth ??
                                    defaultWidth)
                                .clamp(effectiveMin, maxPaneWidth);

                        final splitter = _PaneResizeHandle(
                          key: const ValueKey<String>(
                            'collection_pane_resize_handle',
                          ),
                          onDragStart: () {
                            setState(() {
                              _draggingCollectionPaneWidth = paneWidth;
                            });
                          },
                          onDragDelta: (delta) {
                            setState(() {
                              final base =
                                  _draggingCollectionPaneWidth ?? paneWidth;
                              _draggingCollectionPaneWidth = (base + delta)
                                  .clamp(effectiveMin, maxPaneWidth);
                            });
                          },
                          onDragEnd: () {
                            final committed = _draggingCollectionPaneWidth;
                            setState(() {
                              _draggingCollectionPaneWidth = null;
                            });
                            if (committed != null) {
                              unawaited(
                                context
                                    .read<SettingsProvider>()
                                    .setCollectionPaneWidth(committed),
                              );
                            }
                          },
                          onReset: () {
                            setState(() {
                              _draggingCollectionPaneWidth = null;
                            });
                            unawaited(
                              context
                                  .read<SettingsProvider>()
                                  .setCollectionPaneWidth(null),
                            );
                          },
                        );

                        return SafeArea(
                          top: false,
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppTheme.paneOuterPadding,
                              8,
                              AppTheme.paneOuterPadding,
                              AppTheme.paneOuterPadding,
                            ),
                            child: Row(
                              children: <Widget>[
                                SizedBox(
                                  width: paneWidth,
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: collectionPaneWidget,
                                  ),
                                ),
                                splitter,
                                Expanded(
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: listPane,
                                  ),
                                ),
                                if (showRight) ...<Widget>[
                                  const SizedBox(width: AppTheme.paneGap),
                                  SizedBox(
                                    width: 300,
                                    child: Material(
                                      color: colorScheme.surfaceContainerLow,
                                      shape: paneShape,
                                      clipBehavior: Clip.antiAlias,
                                      child: QuickActionsPane(
                                        section: section,
                                        onClose: () => setState(
                                          () => _showQuickActions = false,
                                        ),
                                        onActionApplied: (count) =>
                                            _notifyActionApplied(
                                              context,
                                              count,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: <Widget>[
                          _MobileCollectionChipsBar(
                            section: section,
                            onOpenAllSheet: () =>
                                _openCollectionsSheet(context),
                          ),
                          Expanded(child: listPane),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _MobileCollectionChipsBar extends StatelessWidget {
  const _MobileCollectionChipsBar({
    required this.section,
    required this.onOpenAllSheet,
  });

  final BookmarkSection section;
  final VoidCallback onOpenAllSheet;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final provider = context.watch<BookmarkProvider>();
    final pinned = provider.pinnedCollectionsFor(section);
    final likedPinned = pinned.where((c) => c.isLikedVideos).toList();
    final watchLaterPinned = pinned.where((c) => c.isWatchLater).toList();
    final showVirtualWatchLater =
        section == BookmarkSection.youtube &&
        !provider.hasRealWatchLaterCollection();
    final collections = provider.regularVisibleCollectionsFor(section);
    final selectedId = provider.selectedCollectionId(section);

    Widget buildPinnedChip(BookmarkCollection col) {
      final count = provider.itemCountForCollection(col.id);
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: DragTarget<BookmarkDragPayload>(
          onWillAcceptWithDetails: (details) => details.data.section == section,
          onAcceptWithDetails: (details) =>
              provider.moveItems(details.data.itemIds, col.id),
          builder: (context, candidates, _) => ChoiceChip(
            avatar: Icon(
              col.isLikedVideos
                  ? Icons.thumb_up_outlined
                  : Icons.watch_later_outlined,
              size: 16,
            ),
            label: Text('${col.title} ($count)'),
            selected: selectedId == col.id || candidates.isNotEmpty,
            onSelected: (_) => provider.selectCollection(section, col.id),
          ),
        ),
      );
    }

    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: const Icon(Icons.folder_copy_outlined, size: 16),
              label: Text(
                section == BookmarkSection.youtube
                    ? l10n.playlists
                    : l10n.folders,
              ),
              onPressed: onOpenAllSheet,
            ),
          ),
          ...likedPinned.map(buildPinnedChip),
          ...watchLaterPinned.map(buildPinnedChip),
          if (showVirtualWatchLater)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: const Icon(Icons.watch_later_outlined, size: 16),
                label: Text(l10n.watchLaterTitle),
                selected: provider.isVirtualWatchLaterSelected,
                onSelected: (_) => provider.selectCollection(
                  BookmarkSection.youtube,
                  BookmarkProvider.virtualWatchLaterId,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                '${l10n.allCollections} (${provider.allItemsCountForSection(section)})',
              ),
              selected: selectedId == null,
              onSelected: (_) => provider.selectCollection(section, null),
            ),
          ),
          ...collections.map((col) {
            final count = provider.itemCountForCollection(col.id);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: DragTarget<BookmarkDragPayload>(
                onWillAcceptWithDetails: (details) =>
                    details.data.section == section,
                onAcceptWithDetails: (details) =>
                    provider.moveItems(details.data.itemIds, col.id),
                builder: (context, candidates, _) => ChoiceChip(
                  label: Text('${col.title} ($count)'),
                  selected: selectedId == col.id || candidates.isNotEmpty,
                  onSelected: (_) => provider.selectCollection(section, col.id),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PaneResizeHandle extends StatefulWidget {
  const _PaneResizeHandle({
    super.key,
    required this.onDragStart,
    required this.onDragDelta,
    required this.onDragEnd,
    required this.onReset,
  });

  final VoidCallback onDragStart;
  final ValueChanged<double> onDragDelta;
  final VoidCallback onDragEnd;
  final VoidCallback onReset;

  @override
  State<_PaneResizeHandle> createState() => _PaneResizeHandleState();
}

class _PaneResizeHandleState extends State<_PaneResizeHandle> {
  bool _hovered = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final active = _hovered || _dragging;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onDoubleTap: widget.onReset,
        onHorizontalDragStart: (_) {
          setState(() => _dragging = true);
          widget.onDragStart();
        },
        onHorizontalDragUpdate: (details) =>
            widget.onDragDelta(details.delta.dx),
        onHorizontalDragEnd: (_) {
          setState(() => _dragging = false);
          widget.onDragEnd();
        },
        onHorizontalDragCancel: () {
          setState(() => _dragging = false);
          widget.onDragEnd();
        },
        child: SizedBox(
          width: 14,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: active ? 4 : 3,
              height: active ? 52 : 36,
              decoration: BoxDecoration(
                color: active
                    ? colorScheme.primary
                    : colorScheme.outlineVariant.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
