import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../providers/bookmark_provider.dart';
import '../providers/user_session_provider.dart';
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

class SectionScreen extends StatefulWidget {
  const SectionScreen({super.key, required this.section});

  final BookmarkSection section;

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  bool _showQuickActions = true;

  BookmarkSection get section => widget.section;

  Future<void> _recheckAccount(BuildContext context) async {
    final session = context.read<UserSessionProvider>();
    final bookmarks = context.read<BookmarkProvider>();
    final result = await session.recheckCapabilities();
    if (!context.mounted || result == null) return;
    bookmarks.applyCapabilityResult(result);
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
    final existing = provider.collectionsFor(section);
    final result = await CollectionEditorDialog.show(
      context,
      section: section,
      availableParents: existing,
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
    } catch (_) {
      // Error surfaced via provider.syncError / PendingChangesBar or SnackBar.
    }
  }

  Future<void> _saveAndSync(BuildContext context) async {
    final l10n = S.of(context);
    final provider = context.read<BookmarkProvider>();
    final user = context.read<UserSessionProvider>().user;
    if (user == null) return;

    try {
      await provider.saveAndSync(section, user: user);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.changesSavedSuccess)));
    } catch (_) {
      // Sync error is displayed directly inside PendingChangesBar.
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
            Icon(
              section == BookmarkSection.youtube
                  ? Icons.play_circle_filled
                  : Icons.bookmarks,
              color: AppTheme.accentFor(section),
            ),
            const SizedBox(width: 8),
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
              isChecking: session.isCheckingCapabilities || session.isSigningIn,
              onRecheck: () => _recheckAccount(context),
              onSwitchAccount:
                  section == BookmarkSection.youtube && user?.isDemo != true
                  ? () => _switchAccount(context)
                  : null,
              onImportChrome: section == BookmarkSection.chrome
                  ? () => ImportDialog.show(context, section: section)
                  : null,
              diagnosticMessage: section == BookmarkSection.youtube
                  ? user?.youtubeDiagnostic
                  : null,
            )
          : Column(
              children: <Widget>[
                if (provider.hasPendingChangesFor(section))
                  PendingChangesBar(
                    diff: provider.diffFor(section),
                    isSyncing: provider.isSyncing,
                    syncError: provider.syncError,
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
                        onAddItem: () => _addItem(context),
                        onEditItem: (item) => _editItem(context, item),
                        onMoveItems: (ids) => _moveItems(context, ids),
                        onDeleteItems: (ids) => _deleteItems(context, ids),
                        onReloadFromSource: () => _reloadFromSource(context),
                        onImportExport: () =>
                            ImportDialog.show(context, section: section),
                      );

                      if (isThreePane && _showQuickActions) {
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
                                  width: 268,
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: collectionPaneWidget,
                                  ),
                                ),
                                const SizedBox(width: AppTheme.paneGap),
                                Expanded(
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: listPane,
                                  ),
                                ),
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
                                          _notifyActionApplied(context, count),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (isWide) {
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
                                Expanded(
                                  flex: 4,
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: collectionPaneWidget,
                                  ),
                                ),
                                const SizedBox(width: AppTheme.paneGap),
                                Expanded(
                                  flex: 6,
                                  child: Material(
                                    color: colorScheme.surfaceContainerLow,
                                    shape: paneShape,
                                    clipBehavior: Clip.antiAlias,
                                    child: listPane,
                                  ),
                                ),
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
                '${l10n.allCollections} (${provider.totalItemsForSection(section)})',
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
