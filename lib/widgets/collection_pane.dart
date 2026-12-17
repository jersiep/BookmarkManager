import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_section.dart';
import '../models/collection_sort.dart';
import '../providers/bookmark_provider.dart';
import 'collection_tile.dart';

class CollectionPane extends StatefulWidget {
  const CollectionPane({
    super.key,
    required this.section,
    required this.onCreateCollection,
    required this.onEditCollection,
    required this.onDeleteCollection,
    this.onImport,
    this.onCollectionSelected,
  });

  static double computeMinHeaderWidth(
    BuildContext context, {
    required BookmarkSection section,
    required bool hasExpandable,
    required bool hasImport,
  }) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final titleText = section == BookmarkSection.youtube
        ? l10n.playlists
        : l10n.folders;

    final titlePainter = TextPainter(
      text: TextSpan(
        text: titleText,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: textScaler,
    )..layout();

    final addPainter = TextPainter(
      text: TextSpan(
        text: l10n.addCollection,
        style: theme.textTheme.labelLarge,
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: textScaler,
    )..layout();

    final addButtonWidth = addPainter.width + 46.0;
    final iconsWidth = (hasExpandable ? 34.0 : 0.0) + (hasImport ? 34.0 : 0.0);
    final total =
        14.0 + titlePainter.width + 12.0 + iconsWidth + 4.0 + addButtonWidth + 10.0;
    return math.max(256.0, total.ceilToDouble());
  }

  final BookmarkSection section;
  final VoidCallback onCreateCollection;
  final ValueChanged<BookmarkCollection> onEditCollection;
  final ValueChanged<BookmarkCollection> onDeleteCollection;
  final VoidCallback? onImport;
  final VoidCallback? onCollectionSelected;

  @override
  State<CollectionPane> createState() => _CollectionPaneState();
}

class _CollectionPaneState extends State<CollectionPane> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  String _searchQuery = '';
  int _lastHandledFocusId = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _collectionSortLabel(S l10n, CollectionSort sort) => switch (sort) {
    CollectionSort.manual => l10n.collectionSortManual,
    CollectionSort.titleAsc => l10n.collectionSortTitleAsc,
    CollectionSort.titleDesc => l10n.collectionSortTitleDesc,
    CollectionSort.latestItemDesc => l10n.collectionSortLatestItemDesc,
    CollectionSort.latestItemAsc => l10n.collectionSortLatestItemAsc,
    CollectionSort.latestPublishedDesc => l10n.collectionSortLatestPublishedDesc,
    CollectionSort.itemCountDesc => l10n.collectionSortItemCountDesc,
    CollectionSort.itemCountAsc => l10n.collectionSortItemCountAsc,
    CollectionSort.createdDesc => l10n.collectionSortCreatedDesc,
    CollectionSort.createdAsc => l10n.collectionSortCreatedAsc,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<BookmarkProvider>();
    final focusReq = provider.pendingFocusRequest;
    final hasPendingFocus =
        focusReq != null &&
        focusReq.section == widget.section &&
        focusReq.id != _lastHandledFocusId;

    final query = hasPendingFocus ? '' : _searchQuery.trim().toLowerCase();
    final isFiltering = query.isNotEmpty;
    final collectionSort = provider.collectionSortMode(widget.section);
    final canReorder = provider.canReorderCollections(
      widget.section,
      isFiltering: isFiltering,
    );
    final itemExtent = CollectionTile.itemExtentFor(context);

    final availableSorts = widget.section == BookmarkSection.youtube
        ? CollectionSort.values
        : CollectionSort.values
              .where((s) => s != CollectionSort.latestPublishedDesc)
              .toList(growable: false);

    final allPinned = provider.pinnedCollectionsFor(widget.section);
    final pinned = isFiltering
        ? allPinned
              .where(
                (col) =>
                    col.title.toLowerCase().contains(query) ||
                    col.description.toLowerCase().contains(query),
              )
              .toList(growable: false)
        : allPinned;

    final collections = isFiltering
        ? provider.filteredRegularCollectionsFor(widget.section, query)
        : provider.regularVisibleCollectionsFor(widget.section);

    final selectedId = provider.selectedCollectionId(widget.section);
    final totalCount = provider.allItemsCountForSection(widget.section);
    final hasExpandable = provider.hasAnyExpandableCollections(widget.section);
    final allCollapsed =
        hasExpandable && provider.areAllCollapsibleCollapsed(widget.section);
    final showVirtualWatchLater =
        widget.section == BookmarkSection.youtube &&
        !provider.hasRealWatchLaterCollection() &&
        (!isFiltering ||
            l10n.watchLaterTitle.toLowerCase().contains(query) ||
            'watch later'.contains(query));
    final likedPinned = pinned.where((c) => c.isLikedVideos).toList();
    final watchLaterPinned = pinned.where((c) => c.isWatchLater).toList();

    final showAllItems =
        !isFiltering || l10n.allCollections.toLowerCase().contains(query);
    final highlightedColId = provider.highlightedCollectionId;

    if (hasPendingFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_searchQuery.isNotEmpty || _searchController.text.isNotEmpty) {
          _searchController.clear();
          setState(() => _searchQuery = '');
        }
        if (!_scrollController.hasClients) return;
        _lastHandledFocusId = focusReq.id;
        final targetId = focusReq.collectionId;
        if (targetId == null) {
          _scrollController.jumpTo(0);
          return;
        }
        final targetIdx = collections.indexWhere((c) => c.id == targetId);
        if (targetIdx >= 0) {
          final pos = _scrollController.position;
          final targetOffset =
              (targetIdx * itemExtent - pos.viewportDimension * 0.35).clamp(
                0.0,
                pos.maxScrollExtent,
              );
          _scrollController.jumpTo(targetOffset);
        } else {
          _scrollController.jumpTo(0);
        }
      });
    }

    Widget buildCollectionTile(
      BookmarkCollection collection,
      int index, {
      bool useKey = true,
    }) {
      final hasChildren = provider.hasChildCollections(collection.id);
      final isCollapsed =
          !isFiltering && provider.isCollectionCollapsed(collection.id);
      final count = isCollapsed
          ? provider.subtreeItemCountForCollection(collection.id)
          : provider.itemCountForCollection(collection.id);
      final latestDate = collectionSort == CollectionSort.latestPublishedDesc
          ? provider.subtreeLatestPublishedForCollection(collection.id)
          : (provider.subtreeLatestDateForCollection(collection.id) ??
                provider.latestDateForCollection(collection.id));

      return CollectionTile(
        key: useKey ? ValueKey<String>(collection.id) : null,
        collection: collection,
        depth: provider.collectionDepth(collection),
        itemCount: count,
        latestDate: latestDate,
        isSelected: selectedId == collection.id,
        isHighlighted: highlightedColId == collection.id,
        reorderIndex: index,
        showTreeIndent: hasExpandable,
        canReorder: canReorder,
        hasChildren: hasChildren,
        isCollapsed: isCollapsed,
        onToggleCollapse: (!isFiltering && hasChildren)
            ? () => provider.toggleCollectionCollapsed(collection.id)
            : null,
        onTap: () {
          provider.selectCollection(widget.section, collection.id);
          widget.onCollectionSelected?.call();
        },
        onEdit: () => widget.onEditCollection(collection),
        onDelete: () => widget.onDeleteCollection(collection),
        onDropItems: (payload) =>
            provider.moveItems(payload.itemIds, collection.id),
      );
    }

    Widget buildPinnedTile(BookmarkCollection col) {
      return DragTarget<BookmarkDragPayload>(
        onWillAcceptWithDetails: (details) =>
            details.data.section == widget.section,
        onAcceptWithDetails: (details) =>
            provider.moveItems(details.data.itemIds, col.id),
        builder: (context, candidates, _) => _TopLevelCollectionTile(
          icon: col.isLikedVideos
              ? (selectedId == col.id
                    ? Icons.thumb_up_rounded
                    : Icons.thumb_up_outlined)
              : (selectedId == col.id
                    ? Icons.watch_later
                    : Icons.watch_later_outlined),
          title: col.title,
          count: provider.itemCountForCollection(col.id),
          isSelected: selectedId == col.id,
          isHighlighted: highlightedColId == col.id,
          isDropHover: candidates.isNotEmpty,
          onTap: () {
            provider.selectCollection(widget.section, col.id);
            widget.onCollectionSelected?.call();
          },
        ),
      );
    }

    final topSection = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.section == BookmarkSection.youtube
                      ? l10n.playlists
                      : l10n.folders,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (hasExpandable && !isFiltering)
                IconButton(
                  tooltip: allCollapsed
                      ? l10n.expandAllFolders
                      : l10n.collapseAllFolders,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                  icon: Icon(
                    allCollapsed ? Icons.unfold_more : Icons.unfold_less,
                    size: 20,
                  ),
                  onPressed: () {
                    if (allCollapsed) {
                      provider.expandAllCollections(widget.section);
                    } else {
                      provider.collapseAllCollections(widget.section);
                    }
                  },
                ),
              if (widget.onImport != null)
                IconButton(
                  tooltip: l10n.importAction,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                  icon: const Icon(Icons.file_open_outlined, size: 20),
                  onPressed: widget.onImport,
                ),
              const SizedBox(width: 4),
              FilledButton.tonalIcon(
                onPressed: widget.onCreateCollection,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.addCollection),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: widget.section == BookmarkSection.youtube
                        ? l10n.searchPlaylistsHint
                        : l10n.searchFoldersHint,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: l10n.clearSearch,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Material(
                color: collectionSort != CollectionSort.manual
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: PopupMenuButton<CollectionSort>(
                  key: const ValueKey<String>('collection_sort_menu_button'),
                  initialValue: collectionSort,
                  position: PopupMenuPosition.under,
                  tooltip:
                      '${l10n.collectionSortTooltip}: ${_collectionSortLabel(l10n, collectionSort)}',
                  onSelected: (next) {
                    provider.setCollectionSortMode(widget.section, next);
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                  },
                  itemBuilder: (context) => availableSorts
                      .map(
                        (mode) => PopupMenuItem<CollectionSort>(
                          value: mode,
                          child: Row(
                            children: <Widget>[
                              Icon(
                                mode == collectionSort ? Icons.check : null,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _collectionSortLabel(l10n, mode),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(growable: false),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.sort_rounded,
                      size: 20,
                      color: collectionSort != CollectionSort.manual
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (collectionSort != CollectionSort.manual)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Material(
              color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 4, 2),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.sort_rounded,
                      size: 14,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _collectionSortLabel(l10n, collectionSort),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey<String>(
                        'collection_sort_lock_manual_button',
                      ),
                      tooltip: l10n.collectionSortLockManual,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.push_pin_outlined, size: 15),
                      onPressed: () {
                        provider.applyCurrentCollectionSortAsManualOrder(
                          widget.section,
                        );
                      },
                    ),
                    IconButton(
                      key: const ValueKey<String>(
                        'collection_sort_reset_manual_button',
                      ),
                      tooltip: l10n.collectionSortResetManual,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close, size: 15),
                      onPressed: () {
                        provider.setCollectionSortMode(
                          widget.section,
                          CollectionSort.manual,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        for (final col in likedPinned) buildPinnedTile(col),
        for (final col in watchLaterPinned) buildPinnedTile(col),
        if (showVirtualWatchLater)
          _TopLevelCollectionTile(
            icon: provider.isVirtualWatchLaterSelected
                ? Icons.watch_later
                : Icons.watch_later_outlined,
            title: l10n.watchLaterTitle,
            count: 0,
            badgeText: l10n.watchLaterApiLimitedBadge,
            isSelected: provider.isVirtualWatchLaterSelected,
            onTap: () {
              provider.selectCollection(
                BookmarkSection.youtube,
                BookmarkProvider.virtualWatchLaterId,
              );
              widget.onCollectionSelected?.call();
            },
          ),
        if (showAllItems)
          _TopLevelCollectionTile(
            icon: selectedId == null
                ? Icons.all_inbox
                : Icons.all_inbox_outlined,
            title: l10n.allCollections,
            count: totalCount,
            trailingAction:
                widget.section == BookmarkSection.youtube &&
                    provider.hasLikedCollection
                ? IconButton(
                    key: const ValueKey<String>(
                      'all_items_toggle_liked_button',
                    ),
                    tooltip: provider.includeLikedInAllItems
                        ? l10n.excludeLikedFromAllTooltip
                        : l10n.includeLikedInAllTooltip,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ),
                    icon: Icon(
                      provider.includeLikedInAllItems
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_off_alt_outlined,
                      size: 16,
                      color: provider.includeLikedInAllItems
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    onPressed: provider.toggleIncludeLikedInAllItems,
                  )
                : null,
            isSelected: selectedId == null,
            onTap: () {
              provider.selectCollection(widget.section, null);
              widget.onCollectionSelected?.call();
            },
          ),
        if (pinned.isNotEmpty || showVirtualWatchLater || showAllItems)
          const Divider(height: 16, indent: 12, endIndent: 12),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 360) {
          return Scrollbar(
            controller: _scrollController,
            interactive: true,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: <Widget>[
                SliverToBoxAdapter(child: topSection),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                  sliver: !canReorder
                      ? SliverFixedExtentList.builder(
                          itemExtent: itemExtent,
                          addAutomaticKeepAlives: false,
                          itemCount: collections.length,
                          itemBuilder: (context, index) =>
                              buildCollectionTile(collections[index], index),
                        )
                      : SliverReorderableList(
                          itemCount: collections.length,
                          onReorderItem: (oldIndex, newIndex) =>
                              provider.reorderCollections(
                                widget.section,
                                oldIndex,
                                newIndex,
                              ),
                          itemBuilder: (context, index) {
                            final col = collections[index];
                            return SizedBox(
                              key: ValueKey<String>(col.id),
                              height: itemExtent,
                              child: buildCollectionTile(
                                col,
                                index,
                                useKey: false,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            topSection,
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: collections.length > 20,
                interactive: true,
                child: !canReorder
                    ? ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                        itemExtent: itemExtent,
                        addAutomaticKeepAlives: false,
                        itemCount: collections.length,
                        itemBuilder: (context, index) =>
                            buildCollectionTile(collections[index], index),
                      )
                    : ReorderableListView.builder(
                        scrollController: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                        buildDefaultDragHandles: false,
                        itemExtent: itemExtent,
                        itemCount: collections.length,
                        onReorderItem: (oldIndex, newIndex) =>
                            provider.reorderCollections(
                              widget.section,
                              oldIndex,
                              newIndex,
                            ),
                        itemBuilder: (context, index) =>
                            buildCollectionTile(collections[index], index),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopLevelCollectionTile extends StatelessWidget {
  const _TopLevelCollectionTile({
    required this.icon,
    required this.title,
    required this.count,
    this.badgeText,
    this.trailingAction,
    required this.isSelected,
    this.isHighlighted = false,
    required this.onTap,
    this.isDropHover = false,
  });

  final IconData icon;
  final String title;
  final int count;
  final String? badgeText;
  final Widget? trailingAction;
  final bool isSelected;
  final bool isHighlighted;
  final bool isDropHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bgColor = isDropHover
        ? colorScheme.primaryContainer
        : (isHighlighted
              ? colorScheme.primaryContainer.withValues(alpha: 0.72)
              : (isSelected
                    ? colorScheme.secondaryContainer
                    : Colors.transparent));

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isDropHover || isHighlighted
              ? BorderSide(color: colorScheme.primary, width: 2)
              : BorderSide.none,
        ),
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsets.fromLTRB(12, 2, 10, 2),
          horizontalTitleGap: 10,
          minLeadingWidth: 24,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: Icon(
            icon,
            size: 20,
            color: isSelected
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (trailingAction != null) ...<Widget>[
                trailingAction!,
                const SizedBox(width: 4),
              ],
              Material(
                color: colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  child: Text(
                    badgeText ?? '$count',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
