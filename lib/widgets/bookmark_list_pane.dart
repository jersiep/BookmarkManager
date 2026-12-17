import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generated/l10n.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/bookmark_sort.dart';
import '../providers/bookmark_provider.dart';
import '../providers/settings_provider.dart';
import 'bookmark_tile.dart';
import 'stats_summary_bar.dart';

class BookmarkListPane extends StatefulWidget {
  const BookmarkListPane({
    super.key,
    required this.section,
    required this.onAddItem,
    required this.onEditItem,
    required this.onMoveItems,
    required this.onDeleteItems,
    required this.onReloadFromSource,
    required this.onImportExport,
  });

  final BookmarkSection section;
  final VoidCallback onAddItem;
  final ValueChanged<BookmarkItem> onEditItem;
  final ValueChanged<List<String>> onMoveItems;
  final ValueChanged<List<String>> onDeleteItems;
  final VoidCallback onReloadFromSource;
  final VoidCallback onImportExport;

  @override
  State<BookmarkListPane> createState() => _BookmarkListPaneState();
}

class _BookmarkListPaneState extends State<BookmarkListPane> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<BookmarkProvider>().searchQuery(widget.section),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final settings = context.watch<SettingsProvider>();

    final visible = bookmarkProvider.visibleItems(widget.section);
    final canReorder = bookmarkProvider.canReorderItems(widget.section);
    final selectedIds = bookmarkProvider.selectedItemIds;
    final searchQuery = bookmarkProvider.searchQuery(widget.section);
    final isAllItems =
        bookmarkProvider.selectedCollectionId(widget.section) == null;
    final collectionTitles = isAllItems
        ? <String, String>{
            for (final col in bookmarkProvider.collectionsFor(widget.section))
              col.id: col.title,
          }
        : const <String, String>{};

    if (_searchController.text != searchQuery) {
      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    final header = _BookmarkListHeader(
      section: widget.section,
      searchController: _searchController,
      searchQuery: searchQuery,
      canReorder: canReorder,
      visibleCount: visible.length,
      onAddItem: widget.onAddItem,
      onMoveItems: widget.onMoveItems,
      onDeleteItems: widget.onDeleteItems,
      onReloadFromSource: widget.onReloadFromSource,
      onImportExport: widget.onImportExport,
    );

    final isVirtualWatchLater =
        widget.section == BookmarkSection.youtube &&
        bookmarkProvider.isVirtualWatchLaterSelected;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTightHeight = constraints.maxHeight < 420;
        if (isVirtualWatchLater) {
          return _WatchLaterUnavailableView(
            onImportTakeout: widget.onImportExport,
          );
        }
        if (isTightHeight) {
          final compactHeader = _BookmarkListHeader(
            section: widget.section,
            searchController: _searchController,
            searchQuery: searchQuery,
            canReorder: canReorder,
            visibleCount: visible.length,
            compactHeader: true,
            onAddItem: widget.onAddItem,
            onMoveItems: widget.onMoveItems,
            onDeleteItems: widget.onDeleteItems,
            onReloadFromSource: widget.onReloadFromSource,
            onImportExport: widget.onImportExport,
          );
          return CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(child: compactHeader),
              if (visible.isEmpty)
                const SliverToBoxAdapter(child: _EmptyListPlaceholder())
              else if (canReorder)
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverReorderableList(
                    itemCount: visible.length,
                    onReorderItem: (oldIndex, newIndex) => bookmarkProvider
                        .reorderItems(widget.section, oldIndex, newIndex),
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      return BookmarkTile(
                        key: ValueKey<String>(item.id),
                        item: item,
                        collectionLabel: isAllItems
                            ? collectionTitles[item.collectionId]
                            : null,
                        onSelectCollection: isAllItems
                            ? () => bookmarkProvider.selectCollection(
                                widget.section,
                                item.collectionId,
                              )
                            : null,
                        isSelected: selectedIds.contains(item.id),
                        selectedIdsForDrag: selectedIds.toList(),
                        compact: settings.compactView,
                        canReorder: true,
                        reorderIndex: index,
                        onToggleSelect: () =>
                            bookmarkProvider.toggleItemSelection(item.id),
                        onEdit: () => widget.onEditItem(item),
                        onMove: () => widget.onMoveItems(<String>[item.id]),
                        onDelete: () => widget.onDeleteItems(<String>[item.id]),
                      );
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverList.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      return BookmarkTile(
                        key: ValueKey<String>(item.id),
                        item: item,
                        collectionLabel: isAllItems
                            ? collectionTitles[item.collectionId]
                            : null,
                        onSelectCollection: isAllItems
                            ? () => bookmarkProvider.selectCollection(
                                widget.section,
                                item.collectionId,
                              )
                            : null,
                        isSelected: selectedIds.contains(item.id),
                        selectedIdsForDrag: selectedIds.toList(),
                        compact: settings.compactView,
                        canReorder: false,
                        reorderIndex: index,
                        onToggleSelect: () =>
                            bookmarkProvider.toggleItemSelection(item.id),
                        onEdit: () => widget.onEditItem(item),
                        onMove: () => widget.onMoveItems(<String>[item.id]),
                        onDelete: () => widget.onDeleteItems(<String>[item.id]),
                      );
                    },
                  ),
                ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            Expanded(
              child: visible.isEmpty
                  ? const _EmptyListPlaceholder()
                  : canReorder
                  ? ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      buildDefaultDragHandles: false,
                      itemCount: visible.length,
                      onReorderItem: (oldIndex, newIndex) => bookmarkProvider
                          .reorderItems(widget.section, oldIndex, newIndex),
                      itemBuilder: (context, index) {
                        final item = visible[index];
                        return BookmarkTile(
                          key: ValueKey<String>(item.id),
                          item: item,
                          collectionLabel: isAllItems
                              ? collectionTitles[item.collectionId]
                              : null,
                          onSelectCollection: isAllItems
                              ? () => bookmarkProvider.selectCollection(
                                  widget.section,
                                  item.collectionId,
                                )
                              : null,
                          isSelected: selectedIds.contains(item.id),
                          selectedIdsForDrag: selectedIds.toList(),
                          compact: settings.compactView,
                          canReorder: true,
                          reorderIndex: index,
                          onToggleSelect: () =>
                              bookmarkProvider.toggleItemSelection(item.id),
                          onEdit: () => widget.onEditItem(item),
                          onMove: () => widget.onMoveItems(<String>[item.id]),
                          onDelete: () =>
                              widget.onDeleteItems(<String>[item.id]),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final item = visible[index];
                        return BookmarkTile(
                          key: ValueKey<String>(item.id),
                          item: item,
                          collectionLabel: isAllItems
                              ? collectionTitles[item.collectionId]
                              : null,
                          onSelectCollection: isAllItems
                              ? () => bookmarkProvider.selectCollection(
                                  widget.section,
                                  item.collectionId,
                                )
                              : null,
                          isSelected: selectedIds.contains(item.id),
                          selectedIdsForDrag: selectedIds.toList(),
                          compact: settings.compactView,
                          canReorder: false,
                          reorderIndex: index,
                          onToggleSelect: () =>
                              bookmarkProvider.toggleItemSelection(item.id),
                          onEdit: () => widget.onEditItem(item),
                          onMove: () => widget.onMoveItems(<String>[item.id]),
                          onDelete: () =>
                              widget.onDeleteItems(<String>[item.id]),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _BookmarkListHeader extends StatelessWidget {
  const _BookmarkListHeader({
    required this.section,
    required this.searchController,
    required this.searchQuery,
    required this.canReorder,
    required this.visibleCount,
    this.compactHeader = false,
    required this.onAddItem,
    required this.onMoveItems,
    required this.onDeleteItems,
    required this.onReloadFromSource,
    required this.onImportExport,
  });

  final BookmarkSection section;
  final TextEditingController searchController;
  final String searchQuery;
  final bool canReorder;
  final int visibleCount;
  final bool compactHeader;
  final VoidCallback onAddItem;
  final ValueChanged<List<String>> onMoveItems;
  final ValueChanged<List<String>> onDeleteItems;
  final VoidCallback onReloadFromSource;
  final VoidCallback onImportExport;

  String _sortLabel(S l10n, BookmarkSort sort) => switch (sort) {
    BookmarkSort.manual => l10n.sortManual,
    BookmarkSort.dateAddedDesc => l10n.sortDateAddedDesc,
    BookmarkSort.dateAddedAsc => l10n.sortDateAddedAsc,
    BookmarkSort.dateUpdatedDesc => l10n.sortDateUpdatedDesc,
    BookmarkSort.titleAsc => l10n.sortTitleAsc,
    BookmarkSort.titleDesc => l10n.sortTitleDesc,
    BookmarkSort.sourceAsc => l10n.sortSourceAsc,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final settings = context.watch<SettingsProvider>();

    final stats = bookmarkProvider.statsFor(section);
    final sort = bookmarkProvider.sortMode(section);
    final selectedIds = bookmarkProvider.selectedItemIds;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: compactHeader
              ? const EdgeInsets.fromLTRB(12, 10, 12, 8)
              : const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: searchController,
                onChanged: (value) =>
                    bookmarkProvider.setSearchQuery(section, value),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            searchController.clear();
                            bookmarkProvider.setSearchQuery(section, '');
                          },
                        )
                      : null,
                ),
              ),
              SizedBox(height: compactHeader ? 6 : 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Material(
                        color: colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.7,
                        ),
                        shape: const StadiumBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: PopupMenuButton<BookmarkSort>(
                          initialValue: sort,
                          position: PopupMenuPosition.under,
                          tooltip: _sortLabel(l10n, sort),
                          onSelected: (next) =>
                              bookmarkProvider.setSortMode(section, next),
                          itemBuilder: (context) => BookmarkSort.values
                              .map(
                                (mode) => PopupMenuItem<BookmarkSort>(
                                  value: mode,
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        mode == sort ? Icons.check : null,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(_sortLabel(l10n, mode)),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: SizedBox(
                            height: 40,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.sort_rounded,
                                    size: 18,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _sortLabel(l10n, sort),
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    size: 20,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (sort != BookmarkSort.manual)
                        TextButton.icon(
                          onPressed: () => bookmarkProvider
                              .applyCurrentSortAsManualOrder(section),
                          icon: const Icon(Icons.push_pin_outlined, size: 16),
                          label: Text(l10n.applySortAsManual),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      IconButton(
                        tooltip: settings.compactView
                            ? l10n.detailedView
                            : l10n.compactView,
                        icon: Icon(
                          settings.compactView
                              ? Icons.view_agenda_outlined
                              : Icons.view_headline_outlined,
                        ),
                        onPressed: () =>
                            settings.setCompactView(!settings.compactView),
                      ),
                      IconButton(
                        tooltip: l10n.reloadFromSource,
                        icon: const Icon(Icons.refresh),
                        onPressed: onReloadFromSource,
                      ),
                      IconButton(
                        tooltip: l10n.importAction,
                        icon: const Icon(Icons.import_export),
                        onPressed: onImportExport,
                      ),
                      const SizedBox(width: 4),
                      FilledButton.icon(
                        onPressed: onAddItem,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addBookmark),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: compactHeader ? 6 : 12),
              StatsSummaryBar(stats: stats),
              if (!canReorder && visibleCount > 1) ...<Widget>[
                SizedBox(height: compactHeader ? 4 : 8),
                Text(
                  l10n.manualOrderTip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (selectedIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Material(
              color: colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.selectedCount(selectedIds.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: <Widget>[
                        TextButton(
                          onPressed: () =>
                              bookmarkProvider.selectAllVisible(section),
                          child: Text(l10n.selectAll),
                        ),
                        TextButton.icon(
                          onPressed: () => onMoveItems(selectedIds.toList()),
                          icon: const Icon(Icons.drive_file_move, size: 16),
                          label: Text(l10n.moveToAction),
                        ),
                        TextButton.icon(
                          onPressed: () => onDeleteItems(selectedIds.toList()),
                          icon: Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: colorScheme.error,
                          ),
                          label: Text(
                            l10n.deleteAction,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.clearSelection,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: bookmarkProvider.clearSelection,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }
}

class _WatchLaterUnavailableView extends StatelessWidget {
  const _WatchLaterUnavailableView({required this.onImportTakeout});

  final VoidCallback onImportTakeout;

  static const String _watchLaterWebUrl =
      'https://www.youtube.com/playlist?list=WL';
  static const String _googlePolicyDocsUrl =
      'https://developers.google.com/youtube/v3/revision_history#september-15,-2016';

  Future<void> _openExternal(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.secondaryContainer,
                    child: Icon(
                      Icons.watch_later_outlined,
                      size: 28,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.watchLaterUnavailableTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.watchLaterUnavailableBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => _openExternal(_watchLaterWebUrl),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(l10n.watchLaterOpenYouTube),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _openExternal(_googlePolicyDocsUrl),
                        icon: const Icon(Icons.policy_outlined, size: 18),
                        label: Text(l10n.watchLaterReadPolicy),
                      ),
                      TextButton.icon(
                        onPressed: onImportTakeout,
                        icon: const Icon(Icons.upload_file_outlined, size: 18),
                        label: Text(l10n.watchLaterImportTakeout),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SelectableText(
                    '$_watchLaterWebUrl\n$_googlePolicyDocsUrl',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyListPlaceholder extends StatelessWidget {
  const _EmptyListPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.inbox_outlined,
              size: 42,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(l10n.emptyListTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.emptyListSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
