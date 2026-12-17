import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_drag_payload.dart';
import '../models/bookmark_section.dart';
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
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookmarkCollection> _filterRegularCollections(
    BookmarkProvider provider,
    String query,
  ) {
    final allRegular = provider
        .collectionsFor(widget.section)
        .where((c) => !c.isPinnedSystemCollection)
        .toList();
    final byId = <String, BookmarkCollection>{
      for (final col in allRegular) col.id: col,
    };

    final matchedIds = <String>{};
    for (final col in allRegular) {
      final matches =
          col.title.toLowerCase().contains(query) ||
          col.description.toLowerCase().contains(query);
      if (!matches) continue;
      matchedIds.add(col.id);

      // Include ancestor folders so nested Chrome results keep tree context.
      var parentId = col.parentId;
      final seen = <String>{col.id};
      while (parentId != null) {
        if (!seen.add(parentId)) break;
        matchedIds.add(parentId);
        parentId = byId[parentId]?.parentId;
      }
    }

    return allRegular.where((c) => matchedIds.contains(c.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final provider = context.watch<BookmarkProvider>();

    final query = _searchQuery.trim().toLowerCase();
    final isFiltering = query.isNotEmpty;

    final allPinned = provider.pinnedCollectionsFor(widget.section);
    final pinned = isFiltering
        ? allPinned
              .where(
                (col) =>
                    col.title.toLowerCase().contains(query) ||
                    col.description.toLowerCase().contains(query),
              )
              .toList()
        : allPinned;

    final collections = isFiltering
        ? _filterRegularCollections(provider, query)
        : provider.regularVisibleCollectionsFor(widget.section);

    final selectedId = provider.selectedCollectionId(widget.section);
    final totalCount = provider.totalItemsForSection(widget.section);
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

    Widget buildCollectionTile(BookmarkCollection collection, int index) {
      final hasChildren = provider.hasChildCollections(collection.id);
      final isCollapsed =
          !isFiltering && provider.isCollectionCollapsed(collection.id);
      final count = isCollapsed
          ? provider.subtreeItemCountForCollection(collection.id)
          : provider.itemCountForCollection(collection.id);

      return CollectionTile(
        key: ValueKey<String>(collection.id),
        collection: collection,
        depth: provider.collectionDepth(collection),
        itemCount: count,
        latestDate: provider.latestDateForCollection(collection.id),
        isSelected: selectedId == collection.id,
        reorderIndex: index,
        showTreeIndent: hasExpandable,
        canReorder: !isFiltering,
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
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.section == BookmarkSection.youtube
                      ? l10n.playlists
                      : l10n.folders,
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
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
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
          return CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(child: topSection),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                sliver: isFiltering
                    ? SliverList.builder(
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
                        itemBuilder: (context, index) =>
                            buildCollectionTile(collections[index], index),
                      ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            topSection,
            Expanded(
              child: isFiltering
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                      itemCount: collections.length,
                      itemBuilder: (context, index) =>
                          buildCollectionTile(collections[index], index),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                      buildDefaultDragHandles: false,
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
    required this.isSelected,
    required this.onTap,
    this.isDropHover = false,
  });

  final IconData icon;
  final String title;
  final int count;
  final String? badgeText;
  final bool isSelected;
  final bool isDropHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bgColor = isDropHover
        ? colorScheme.primaryContainer
        : (isSelected ? colorScheme.secondaryContainer : Colors.transparent);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isDropHover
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
          trailing: Material(
            color: colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              child: Text(
                badgeText ?? '$count',
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
