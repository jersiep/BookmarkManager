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
    this.scrollableHeader = false,
  });

  final BookmarkSection section;
  final VoidCallback onAddItem;
  final ValueChanged<BookmarkItem> onEditItem;
  final ValueChanged<List<String>> onMoveItems;
  final ValueChanged<List<String>> onDeleteItems;
  final VoidCallback onReloadFromSource;
  final VoidCallback onImportExport;
  final bool scrollableHeader;

  @override
  State<BookmarkListPane> createState() => _BookmarkListPaneState();
}

class _BookmarkListPaneState extends State<BookmarkListPane> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  final GlobalKey _scrollableHeaderKey = GlobalKey();
  String? _lastSelectedCollectionId;
  int _lastHandledFocusId = 0;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BookmarkProvider>();
    _searchController = TextEditingController(
      text: provider.searchQuery(widget.section),
    );
    _lastSelectedCollectionId = provider.selectedCollectionId(widget.section);
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkProvider = context.watch<BookmarkProvider>();
    final settings = context.watch<SettingsProvider>();

    final visible = bookmarkProvider.visibleItems(widget.section);
    final canReorder = bookmarkProvider.canReorderItems(widget.section);
    final selectedIds = bookmarkProvider.selectedItemIdsFor(widget.section);
    final selectedIdsForDrag = selectedIds.isEmpty
        ? const <String>[]
        : selectedIds.toList(growable: false);
    final searchQuery = bookmarkProvider.searchQuery(widget.section);
    final selectedCollectionId = bookmarkProvider.selectedCollectionId(
      widget.section,
    );
    if (_lastSelectedCollectionId != selectedCollectionId) {
      _lastSelectedCollectionId = selectedCollectionId;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }

    final isAllItems = selectedCollectionId == null;
    final collectionTitles = isAllItems
        ? bookmarkProvider.collectionTitlesFor(widget.section)
        : const <String, String>{};
    final itemExtent = BookmarkTile.itemExtentFor(
      context,
      compact: settings.compactView,
    );
    final highlightedItemId = bookmarkProvider.highlightedItemId;
    final focusReq = bookmarkProvider.pendingFocusRequest;
    if (focusReq != null &&
        focusReq.section == widget.section &&
        focusReq.id != _lastHandledFocusId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        _lastHandledFocusId = focusReq.id;
        final targetItemId = focusReq.itemId;
        if (targetItemId == null) {
          _scrollController.jumpTo(0);
          return;
        }
        final targetIdx = visible.indexWhere((i) => i.id == targetItemId);
        if (targetIdx >= 0) {
          final pos = _scrollController.position;
          final headerBox =
              _scrollableHeaderKey.currentContext?.findRenderObject()
                  as RenderBox?;
          final headerOffset = headerBox?.size.height ?? 0.0;
          final targetOffset =
              (headerOffset +
                      targetIdx * itemExtent -
                      pos.viewportDimension * 0.35)
                  .clamp(0.0, pos.maxScrollExtent);
          _scrollController.jumpTo(targetOffset);
        }
      });
    }

    if (_searchController.text != searchQuery) {
      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    Widget buildTile(int index, {required bool reorderable}) {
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
        isHighlighted: highlightedItemId == item.id,
        selectedIdsForDrag: selectedIdsForDrag,
        compact: settings.compactView,
        canReorder: reorderable,
        reorderIndex: index,
        onToggleSelect: () => bookmarkProvider.toggleItemSelection(item.id),
        onEdit: () => widget.onEditItem(item),
        onMove: () => widget.onMoveItems(<String>[item.id]),
        onDelete: () => widget.onDeleteItems(<String>[item.id]),
      );
    }

    final isVirtualWatchLater =
        widget.section == BookmarkSection.youtube &&
        bookmarkProvider.isVirtualWatchLaterSelected;

    Widget buildHeader({required bool compactHeader}) => _BookmarkListHeader(
      section: widget.section,
      searchController: _searchController,
      searchQuery: searchQuery,
      canReorder: canReorder,
      visibleCount: visible.length,
      compactHeader: compactHeader,
      onAddItem: widget.onAddItem,
      onReloadFromSource: widget.onReloadFromSource,
      onImportExport: widget.onImportExport,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTightHeight = constraints.maxHeight < 420;
        final useScrollableHeader = widget.scrollableHeader || isTightHeight;
        if (isVirtualWatchLater) {
          return _WatchLaterUnavailableView(
            onImportTakeout: widget.onImportExport,
          );
        }
        if (useScrollableHeader) {
          final scrollableHeaderWidget = buildHeader(compactHeader: true);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (selectedIds.isNotEmpty)
                _SelectionActionBar(
                  section: widget.section,
                  selectedIds: selectedIds,
                  onMoveItems: widget.onMoveItems,
                  onDeleteItems: widget.onDeleteItems,
                  compact: true,
                ),
              Expanded(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: visible.length > 30,
                  interactive: true,
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: KeyedSubtree(
                          key: _scrollableHeaderKey,
                          child: scrollableHeaderWidget,
                        ),
                      ),
                      if (visible.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyListPlaceholder(),
                        )
                      else if (canReorder)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                          sliver: SliverReorderableList(
                            itemCount: visible.length,
                            onReorderItem: (oldIndex, newIndex) =>
                                bookmarkProvider.reorderItems(
                                  widget.section,
                                  oldIndex,
                                  newIndex,
                                ),
                            itemBuilder: (context, index) => SizedBox(
                              key: ValueKey<String>(visible[index].id),
                              height: itemExtent,
                              child: buildTile(index, reorderable: true),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                          sliver: SliverFixedExtentList.builder(
                            itemExtent: itemExtent,
                            addAutomaticKeepAlives: false,
                            itemCount: visible.length,
                            itemBuilder: (context, index) =>
                                buildTile(index, reorderable: false),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            buildHeader(compactHeader: false),
            if (selectedIds.isNotEmpty)
              _SelectionActionBar(
                section: widget.section,
                selectedIds: selectedIds,
                onMoveItems: widget.onMoveItems,
                onDeleteItems: widget.onDeleteItems,
              ),
            Expanded(
              child: visible.isEmpty
                  ? const _EmptyListPlaceholder()
                  : Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: visible.length > 30,
                      interactive: true,
                      child: canReorder
                          ? ReorderableListView.builder(
                              scrollController: _scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                16,
                              ),
                              buildDefaultDragHandles: false,
                              itemExtent: itemExtent,
                              itemCount: visible.length,
                              onReorderItem: (oldIndex, newIndex) =>
                                  bookmarkProvider.reorderItems(
                                    widget.section,
                                    oldIndex,
                                    newIndex,
                                  ),
                              itemBuilder: (context, index) =>
                                  buildTile(index, reorderable: true),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                16,
                              ),
                              itemExtent: itemExtent,
                              addAutomaticKeepAlives: false,
                              itemCount: visible.length,
                              itemBuilder: (context, index) =>
                                  buildTile(index, reorderable: false),
                            ),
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
                      if (sort != BookmarkSort.manual &&
                          searchQuery.trim().isEmpty)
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
              if (section == BookmarkSection.youtube &&
                  bookmarkProvider.selectedCollectionId(section) == null &&
                  bookmarkProvider.hasLikedCollection) ...<Widget>[
                SizedBox(height: compactHeader ? 4 : 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    key: const ValueKey<String>(
                      'all_items_include_liked_chip',
                    ),
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      bookmarkProvider.includeLikedInAllItems
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_off_alt_outlined,
                      size: 16,
                    ),
                    label: Text(l10n.includeLikedInAllLabel),
                    selected: bookmarkProvider.includeLikedInAllItems,
                    onSelected: bookmarkProvider.setIncludeLikedInAllItems,
                  ),
                ),
              ],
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
        const Divider(height: 1),
      ],
    );
  }
}

class _SelectionActionBar extends StatelessWidget {
  const _SelectionActionBar({
    required this.section,
    required this.selectedIds,
    required this.onMoveItems,
    required this.onDeleteItems,
    this.compact = false,
  });

  final BookmarkSection section;
  final Set<String> selectedIds;
  final ValueChanged<List<String>> onMoveItems;
  final ValueChanged<List<String>> onDeleteItems;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bookmarkProvider = context.read<BookmarkProvider>();

    return Padding(
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 6, 12, 6)
          : const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
