import 'package:material_ui/material_ui.dart';

import '../api/youtube_api.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/bookmark_sort.dart';
import '../models/workspace_diff.dart';
import '../models/workspace_stats.dart';
import '../models/youtube_subscription.dart';
import '../services/account_capability_service.dart';
import '../services/chrome_bookmark_parser.dart';
import '../services/chrome_local_reader.dart';
import '../services/demo_workspace_service.dart';
import '../services/workspace_cleanup_service.dart';
import '../services/workspace_diff_service.dart';
import '../utils/url_utils.dart';

class BookmarkProvider extends ChangeNotifier {
  static const String virtualWatchLaterId = '__yt_virtual_watch_later__';

  BookmarkProvider({
    required YouTubeApi youtubeApi,
    ChromeLocalReader chromeReader = const ChromeLocalReader(),
    ChromeBookmarkParser chromeParser = const ChromeBookmarkParser(),
    WorkspaceDiffService diffService = const WorkspaceDiffService(),
    WorkspaceCleanupService cleanupService = const WorkspaceCleanupService(),
  }) : _youtubeApi = youtubeApi,
       _chromeReader = chromeReader,
       _chromeParser = chromeParser,
       _diffService = diffService,
       _cleanupService = cleanupService;

  final YouTubeApi _youtubeApi;
  final ChromeLocalReader _chromeReader;
  final ChromeBookmarkParser _chromeParser;
  final WorkspaceDiffService _diffService;
  final WorkspaceCleanupService _cleanupService;

  List<BookmarkCollection> _committedCollections = <BookmarkCollection>[];
  List<BookmarkItem> _committedItems = <BookmarkItem>[];
  List<BookmarkCollection> _workingCollections = <BookmarkCollection>[];
  List<BookmarkItem> _workingItems = <BookmarkItem>[];
  String? _originalChromeJson;

  final Map<BookmarkSection, String?> _selectedCollectionIds =
      <BookmarkSection, String?>{
        BookmarkSection.youtube: null,
        BookmarkSection.chrome: null,
      };
  final Map<BookmarkSection, BookmarkSort> _sortModes =
      <BookmarkSection, BookmarkSort>{
        BookmarkSection.youtube: BookmarkSort.manual,
        BookmarkSection.chrome: BookmarkSort.manual,
      };
  final Map<BookmarkSection, String> _searchQueries = <BookmarkSection, String>{
    BookmarkSection.youtube: '',
    BookmarkSection.chrome: '',
  };

  final Set<String> _selectedItemIds = <String>{};
  final Set<String> _collapsedCollectionIds = <String>{};
  int _localIdCounter = 0;
  bool _isSyncing = false;
  String? _syncError;
  List<YouTubeSubscription>? _demoSubscriptions;

  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;
  Set<String> get selectedItemIds => Set<String>.unmodifiable(_selectedItemIds);

  String? selectedCollectionId(BookmarkSection section) =>
      _selectedCollectionIds[section];

  bool hasRealWatchLaterCollection() => _workingCollections.any(
    (c) => c.section == BookmarkSection.youtube && c.isWatchLater,
  );

  bool get isVirtualWatchLaterSelected =>
      _selectedCollectionIds[BookmarkSection.youtube] == virtualWatchLaterId &&
      !hasRealWatchLaterCollection();

  BookmarkSort sortMode(BookmarkSection section) =>
      _sortModes[section] ?? BookmarkSort.manual;

  String searchQuery(BookmarkSection section) => _searchQueries[section] ?? '';

  WorkspaceDiff diffFor(BookmarkSection section) {
    return _diffService.computeDiff(
      section: section,
      committedCollections: _committedCollections,
      committedItems: _committedItems,
      workingCollections: _workingCollections,
      workingItems: _workingItems,
    );
  }

  bool hasPendingChangesFor(BookmarkSection section) =>
      diffFor(section).isNotEmpty;

  bool get hasAnyPendingChanges =>
      hasPendingChangesFor(BookmarkSection.youtube) ||
      hasPendingChangesFor(BookmarkSection.chrome);

  void loadInitialSnapshot({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    String? originalChromeJson,
  }) {
    _committedCollections = List<BookmarkCollection>.from(collections);
    _committedItems = List<BookmarkItem>.from(items);
    _workingCollections = List<BookmarkCollection>.from(collections);
    _workingItems = List<BookmarkItem>.from(items);
    _originalChromeJson = originalChromeJson;
    _selectedCollectionIds[BookmarkSection.youtube] = null;
    _selectedCollectionIds[BookmarkSection.chrome] = null;
    _searchQueries[BookmarkSection.youtube] = '';
    _searchQueries[BookmarkSection.chrome] = '';
    _selectedItemIds.clear();
    _collapsedCollectionIds.clear();
    _demoSubscriptions = null;
    _syncError = null;
    notifyListeners();
  }

  void clearWorkspace() {
    _committedCollections = <BookmarkCollection>[];
    _committedItems = <BookmarkItem>[];
    _workingCollections = <BookmarkCollection>[];
    _workingItems = <BookmarkItem>[];
    _originalChromeJson = null;
    _selectedCollectionIds[BookmarkSection.youtube] = null;
    _selectedCollectionIds[BookmarkSection.chrome] = null;
    _searchQueries[BookmarkSection.youtube] = '';
    _searchQueries[BookmarkSection.chrome] = '';
    _selectedItemIds.clear();
    _collapsedCollectionIds.clear();
    _demoSubscriptions = null;
    _syncError = null;
    notifyListeners();
  }

  void applyCapabilityResult(CapabilityProbeResult result) {
    loadInitialSnapshot(
      collections: result.collections,
      items: result.items,
      originalChromeJson: result.originalChromeJson,
    );
  }

  List<BookmarkCollection> collectionsFor(BookmarkSection section) {
    final all = _workingCollections.where((c) => c.section == section).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    if (section != BookmarkSection.chrome) {
      return all;
    }

    // Order Chrome folders hierarchically so nested children appear beneath parents.
    final ordered = <BookmarkCollection>[];
    final visited = <String>{};
    void visit(String? parentId) {
      for (final col in all) {
        if (col.parentId == parentId && visited.add(col.id)) {
          ordered.add(col);
          visit(col.id);
        }
      }
    }

    visit(null);
    for (final orphan in all) {
      if (visited.add(orphan.id)) {
        ordered.add(orphan);
      }
    }
    return ordered;
  }

  int collectionDepth(BookmarkCollection collection) {
    if (collection.section != BookmarkSection.chrome) return 0;
    var depth = 0;
    var currentParentId = collection.parentId;
    final seen = <String>{collection.id};
    while (currentParentId != null && depth < 6) {
      if (!seen.add(currentParentId)) break;
      final parent = _workingCollections
          .where((c) => c.id == currentParentId)
          .firstOrNull;
      if (parent == null) break;
      depth++;
      currentParentId = parent.parentId;
    }
    return depth;
  }

  int itemCountForCollection(String collectionId) {
    return _workingItems.where((i) => i.collectionId == collectionId).length;
  }

  bool isCollectionCollapsed(String collectionId) =>
      _collapsedCollectionIds.contains(collectionId);

  bool hasChildCollections(String collectionId) =>
      _workingCollections.any((c) => c.parentId == collectionId);

  bool hasAnyExpandableCollections(BookmarkSection section) {
    final sectionCols = _workingCollections
        .where((c) => c.section == section)
        .toList();
    return sectionCols.any(
      (col) => sectionCols.any((child) => child.parentId == col.id),
    );
  }

  bool areAllCollapsibleCollapsed(BookmarkSection section) {
    final sectionCols = _workingCollections
        .where((c) => c.section == section)
        .toList();
    final parents = sectionCols.where(
      (col) => sectionCols.any((child) => child.parentId == col.id),
    );
    if (parents.isEmpty) return false;
    return parents.every((col) => _collapsedCollectionIds.contains(col.id));
  }

  List<BookmarkCollection> visibleCollectionsFor(BookmarkSection section) {
    final ordered = collectionsFor(section);
    if (_collapsedCollectionIds.isEmpty) return ordered;

    final byId = <String, BookmarkCollection>{
      for (final col in ordered) col.id: col,
    };

    bool hasCollapsedAncestor(BookmarkCollection col) {
      var parentId = col.parentId;
      final seen = <String>{col.id};
      while (parentId != null) {
        if (!seen.add(parentId)) break;
        if (_collapsedCollectionIds.contains(parentId)) return true;
        parentId = byId[parentId]?.parentId;
      }
      return false;
    }

    return ordered.where((col) => !hasCollapsedAncestor(col)).toList();
  }

  List<BookmarkCollection> pinnedCollectionsFor(BookmarkSection section) {
    final pinned = _workingCollections
        .where((c) => c.section == section && c.isPinnedSystemCollection)
        .toList();
    pinned.sort((a, b) {
      final aRank = a.isLikedVideos ? 0 : 1;
      final bRank = b.isLikedVideos ? 0 : 1;
      final rankCompare = aRank.compareTo(bRank);
      return rankCompare != 0 ? rankCompare : a.order.compareTo(b.order);
    });
    return pinned;
  }

  List<BookmarkCollection> regularVisibleCollectionsFor(
    BookmarkSection section,
  ) {
    return visibleCollectionsFor(section)
        .where((c) => !c.isPinnedSystemCollection)
        .toList();
  }

  int subtreeItemCountForCollection(String collectionId) {
    final descendants = <String>{collectionId};
    var added = true;
    while (added) {
      added = false;
      for (final col in _workingCollections) {
        if (col.parentId != null &&
            descendants.contains(col.parentId) &&
            descendants.add(col.id)) {
          added = true;
        }
      }
    }
    return _workingItems
        .where((i) => descendants.contains(i.collectionId))
        .length;
  }

  void toggleCollectionCollapsed(String collectionId) {
    if (!_collapsedCollectionIds.add(collectionId)) {
      _collapsedCollectionIds.remove(collectionId);
    }
    notifyListeners();
  }

  void collapseAllCollections(BookmarkSection section) {
    final sectionCols = _workingCollections
        .where((c) => c.section == section)
        .toList();
    for (final col in sectionCols) {
      if (sectionCols.any((child) => child.parentId == col.id)) {
        _collapsedCollectionIds.add(col.id);
      }
    }
    notifyListeners();
  }

  void expandAllCollections(BookmarkSection section) {
    final sectionIds = _workingCollections
        .where((c) => c.section == section)
        .map((c) => c.id)
        .toSet();
    _collapsedCollectionIds.removeAll(sectionIds);
    notifyListeners();
  }

  DateTime? latestDateForCollection(String collectionId) {
    DateTime? latest;
    for (final item in _workingItems) {
      if (item.collectionId != collectionId) continue;
      if (latest == null || item.addedAt.isAfter(latest)) {
        latest = item.addedAt;
      }
    }
    return latest;
  }

  int totalItemsForSection(BookmarkSection section) {
    return _workingItems.where((i) => i.section == section).length;
  }

  List<BookmarkItem> allItemsForSection(BookmarkSection section) {
    return _workingItems.where((i) => i.section == section).toList();
  }

  List<BookmarkItem> visibleItems(BookmarkSection section) {
    final selectedCol = _selectedCollectionIds[section];
    final query = (_searchQueries[section] ?? '').trim().toLowerCase();
    final sort = sortMode(section);

    final filtered = _workingItems.where((item) {
      if (item.section != section) return false;
      if (selectedCol != null && item.collectionId != selectedCol) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.url.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.notes.toLowerCase().contains(query) ||
          item.tags.any((t) => t.toLowerCase().contains(query));
    }).toList();

    filtered.sort((a, b) {
      switch (sort) {
        case BookmarkSort.manual:
          final colCompare = a.collectionId.compareTo(b.collectionId);
          if (selectedCol == null && colCompare != 0) {
            return colCompare;
          }
          return a.order.compareTo(b.order);
        case BookmarkSort.dateAddedDesc:
          return b.addedAt.compareTo(a.addedAt);
        case BookmarkSort.dateAddedAsc:
          return a.addedAt.compareTo(b.addedAt);
        case BookmarkSort.dateUpdatedDesc:
          return b.updatedAt.compareTo(a.updatedAt);
        case BookmarkSort.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case BookmarkSort.titleDesc:
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
        case BookmarkSort.sourceAsc:
          final subCmp = a.subtitle.toLowerCase().compareTo(
            b.subtitle.toLowerCase(),
          );
          return subCmp != 0
              ? subCmp
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });

    return filtered;
  }

  WorkspaceStats statsFor(BookmarkSection section) {
    final sectionCollections = _workingCollections
        .where((c) => c.section == section)
        .toList();
    final sectionItems = _workingItems
        .where((i) => i.section == section)
        .toList();
    final visible = visibleItems(section);

    DateTime? oldest;
    DateTime? newest;
    final dateSource = visible.isNotEmpty ? visible : sectionItems;
    for (final item in dateSource) {
      if (oldest == null || item.addedAt.isBefore(oldest)) {
        oldest = item.addedAt;
      }
      if (newest == null || item.addedAt.isAfter(newest)) {
        newest = item.addedAt;
      }
    }

    return WorkspaceStats(
      collectionCount: sectionCollections.length,
      totalItemCount: sectionItems.length,
      visibleItemCount: visible.length,
      oldestDate: oldest,
      newestDate: newest,
    );
  }

  bool canReorderItems(BookmarkSection section) {
    if (section == BookmarkSection.youtube && isVirtualWatchLaterSelected) {
      return false;
    }
    return _selectedCollectionIds[section] != null &&
        sortMode(section) == BookmarkSort.manual &&
        (_searchQueries[section] ?? '').trim().isEmpty;
  }

  void selectCollection(BookmarkSection section, String? collectionId) {
    var revealed = false;
    if (collectionId != null) {
      final byId = <String, BookmarkCollection>{
        for (final c in _workingCollections) c.id: c,
      };
      var parentId = byId[collectionId]?.parentId;
      final seen = <String>{collectionId};
      while (parentId != null) {
        if (!seen.add(parentId)) break;
        if (_collapsedCollectionIds.remove(parentId)) {
          revealed = true;
        }
        parentId = byId[parentId]?.parentId;
      }
    }
    if (_selectedCollectionIds[section] == collectionId && !revealed) return;
    _selectedCollectionIds[section] = collectionId;
    _selectedItemIds.clear();
    notifyListeners();
  }

  void setSortMode(BookmarkSection section, BookmarkSort mode) {
    if (_sortModes[section] == mode) return;
    _sortModes[section] = mode;
    notifyListeners();
  }

  void setSearchQuery(BookmarkSection section, String query) {
    if (_searchQueries[section] == query) return;
    _searchQueries[section] = query;
    notifyListeners();
  }

  void toggleItemSelection(String itemId) {
    if (!_selectedItemIds.add(itemId)) {
      _selectedItemIds.remove(itemId);
    }
    notifyListeners();
  }

  void selectAllVisible(BookmarkSection section) {
    for (final item in visibleItems(section)) {
      _selectedItemIds.add(item.id);
    }
    notifyListeners();
  }

  void clearSelection() {
    if (_selectedItemIds.isEmpty) return;
    _selectedItemIds.clear();
    notifyListeners();
  }

  // --- Working-copy mutations (staged until Save & Sync or Cancel) ---

  BookmarkCollection createCollection({
    required BookmarkSection section,
    required String title,
    String description = '',
    String? parentId,
  }) {
    final now = DateTime.now().toUtc();
    final existing = _workingCollections
        .where((c) => c.section == section)
        .toList();
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((c) => c.order).reduce((a, b) => a > b ? a : b) + 1;

    final created = BookmarkCollection(
      id: 'col_${section.name}_${now.microsecondsSinceEpoch}_${++_localIdCounter}',
      section: section,
      parentId: section == BookmarkSection.chrome ? parentId : null,
      title: title.trim(),
      description: description.trim(),
      order: nextOrder,
      createdAt: now,
      updatedAt: now,
    );

    _workingCollections = <BookmarkCollection>[..._workingCollections, created];
    if (created.parentId != null) {
      _collapsedCollectionIds.remove(created.parentId);
    }
    _selectedCollectionIds[section] = created.id;
    notifyListeners();
    return created;
  }

  void updateCollection({
    required String collectionId,
    required String title,
    String? description,
    String? parentId,
    bool updateParentId = false,
  }) {
    final now = DateTime.now().toUtc();
    _workingCollections = _workingCollections.map((c) {
      if (c.id != collectionId) return c;
      return c.copyWith(
        title: title.trim(),
        description: description?.trim() ?? c.description,
        parentId: updateParentId && c.section == BookmarkSection.chrome
            ? (parentId == collectionId ? c.parentId : parentId)
            : c.parentId,
        clearParentId:
            updateParentId &&
            parentId == null &&
            c.section == BookmarkSection.chrome,
        updatedAt: now,
      );
    }).toList();
    notifyListeners();
  }

  void deleteCollection(String collectionId) {
    final target = _workingCollections
        .where((c) => c.id == collectionId)
        .firstOrNull;
    if (target == null) return;

    final toRemove = <String>{collectionId};
    var added = true;
    while (added) {
      added = false;
      for (final col in _workingCollections) {
        if (col.parentId != null &&
            toRemove.contains(col.parentId) &&
            toRemove.add(col.id)) {
          added = true;
        }
      }
    }

    _workingCollections = _workingCollections
        .where((c) => !toRemove.contains(c.id))
        .toList();
    final removedItemIds = _workingItems
        .where((i) => toRemove.contains(i.collectionId))
        .map((i) => i.id)
        .toSet();
    _workingItems = _workingItems
        .where((i) => !toRemove.contains(i.collectionId))
        .toList();
    _selectedItemIds.removeAll(removedItemIds);
    _collapsedCollectionIds.removeAll(toRemove);

    if (toRemove.contains(_selectedCollectionIds[target.section])) {
      _selectedCollectionIds[target.section] = null;
    }
    _normalizeCollectionOrders(target.section);
    notifyListeners();
  }

  void reorderCollections(BookmarkSection section, int oldIndex, int newIndex) {
    final visible = regularVisibleCollectionsFor(section);
    if (oldIndex < 0 ||
        oldIndex >= visible.length ||
        newIndex < 0 ||
        newIndex >= visible.length ||
        oldIndex == newIndex) {
      return;
    }

    final list = collectionsFor(section);
    final moved = visible[oldIndex];
    final targetAnchor = visible[newIndex];
    final fullOldIndex = list.indexWhere((c) => c.id == moved.id);
    final fullNewIndex = list.indexWhere((c) => c.id == targetAnchor.id);
    if (fullOldIndex < 0 || fullNewIndex < 0) return;

    list.removeAt(fullOldIndex);
    list.insert(fullNewIndex, moved);

    final orderMap = <String, int>{
      for (var i = 0; i < list.length; i++) list[i].id: i,
    };
    _workingCollections = _workingCollections.map((c) {
      final order = orderMap[c.id];
      return order == null ? c : c.copyWith(order: order);
    }).toList();
    notifyListeners();
  }

  BookmarkItem addItem({
    required BookmarkSection section,
    required String collectionId,
    required String title,
    required String url,
    String subtitle = '',
    String? thumbnailUrl,
    String notes = '',
    List<String> tags = const <String>[],
    DateTime? addedAt,
  }) {
    final now = DateTime.now().toUtc();
    final normalizedUrl = UrlUtils.normalizeUrl(url);
    final videoId = section == BookmarkSection.youtube
        ? UrlUtils.extractYouTubeVideoId(normalizedUrl)
        : null;
    final resolvedThumb =
        thumbnailUrl ??
        (videoId != null ? UrlUtils.youtubeThumbnailUrl(videoId) : null);
    final resolvedSubtitle = subtitle.trim().isNotEmpty
        ? subtitle.trim()
        : (section == BookmarkSection.youtube
              ? 'YouTube'
              : UrlUtils.extractHost(normalizedUrl));

    final inCollection = _workingItems
        .where((i) => i.collectionId == collectionId)
        .toList();
    final nextOrder = inCollection.isEmpty
        ? 0
        : inCollection.map((i) => i.order).reduce((a, b) => a > b ? a : b) + 1;

    final item = BookmarkItem(
      id: 'item_${section.name}_${now.microsecondsSinceEpoch}_${++_localIdCounter}',
      section: section,
      collectionId: collectionId,
      title: title.trim(),
      url: normalizedUrl,
      subtitle: resolvedSubtitle,
      thumbnailUrl: resolvedThumb,
      notes: notes.trim(),
      tags: tags,
      order: nextOrder,
      addedAt: (addedAt ?? now).toUtc(),
      updatedAt: now,
    );

    _workingItems = <BookmarkItem>[..._workingItems, item];
    notifyListeners();
    return item;
  }

  void updateItem({
    required String itemId,
    required String collectionId,
    required String title,
    required String url,
    String? subtitle,
    String? thumbnailUrl,
    String? notes,
    List<String>? tags,
    DateTime? addedAt,
  }) {
    final now = DateTime.now().toUtc();
    final normalizedUrl = UrlUtils.normalizeUrl(url);
    _workingItems = _workingItems.map((item) {
      if (item.id != itemId) return item;
      final moved = item.collectionId != collectionId;
      final newOrder = moved
          ? _nextItemOrderInCollection(collectionId)
          : item.order;
      final videoId = item.section == BookmarkSection.youtube
          ? UrlUtils.extractYouTubeVideoId(normalizedUrl)
          : null;
      return item.copyWith(
        collectionId: collectionId,
        title: title.trim(),
        url: normalizedUrl,
        subtitle: subtitle?.trim() ?? item.subtitle,
        thumbnailUrl:
            thumbnailUrl ??
            item.thumbnailUrl ??
            (videoId != null ? UrlUtils.youtubeThumbnailUrl(videoId) : null),
        notes: notes?.trim() ?? item.notes,
        tags: tags ?? item.tags,
        addedAt: (addedAt ?? item.addedAt).toUtc(),
        updatedAt: now,
        order: newOrder,
      );
    }).toList();
    notifyListeners();
  }

  void deleteItems(Iterable<String> ids) {
    final idSet = ids.toSet();
    if (idSet.isEmpty) return;

    final affectedCols = _workingItems
        .where((i) => idSet.contains(i.id))
        .map((i) => i.collectionId)
        .toSet();
    _workingItems = _workingItems.where((i) => !idSet.contains(i.id)).toList();
    _selectedItemIds.removeAll(idSet);
    for (final colId in affectedCols) {
      _normalizeItemOrders(colId);
    }
    notifyListeners();
  }

  void reorderItems(BookmarkSection section, int oldIndex, int newIndex) {
    final collectionId = _selectedCollectionIds[section];
    if (collectionId == null) return;

    final list = visibleItems(section);
    if (oldIndex < 0 ||
        oldIndex >= list.length ||
        newIndex < 0 ||
        newIndex >= list.length ||
        oldIndex == newIndex) {
      return;
    }

    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);

    final orderMap = <String, int>{
      for (var i = 0; i < list.length; i++) list[i].id: i,
    };
    final now = DateTime.now().toUtc();
    _workingItems = _workingItems.map((item) {
      final order = orderMap[item.id];
      return order == null ? item : item.copyWith(order: order, updatedAt: now);
    }).toList();
    notifyListeners();
  }

  void applyCurrentSortAsManualOrder(BookmarkSection section) {
    final selectedCol = _selectedCollectionIds[section];
    final currentVisible = visibleItems(section);
    final now = DateTime.now().toUtc();

    if (selectedCol != null) {
      final orderMap = <String, int>{
        for (var i = 0; i < currentVisible.length; i++) currentVisible[i].id: i,
      };
      _workingItems = _workingItems.map((item) {
        final newOrder = orderMap[item.id];
        return newOrder == null
            ? item
            : item.copyWith(order: newOrder, updatedAt: now);
      }).toList();
    } else {
      final grouped = <String, int>{};
      final orderMap = <String, int>{};
      for (final item in currentVisible) {
        final idx = grouped[item.collectionId] ?? 0;
        orderMap[item.id] = idx;
        grouped[item.collectionId] = idx + 1;
      }
      _workingItems = _workingItems.map((item) {
        final newOrder = orderMap[item.id];
        return newOrder == null
            ? item
            : item.copyWith(order: newOrder, updatedAt: now);
      }).toList();
    }

    _sortModes[section] = BookmarkSort.manual;
    notifyListeners();
  }

  void moveItems(Iterable<String> itemIds, String targetCollectionId) {
    final idSet = itemIds.toSet();
    if (idSet.isEmpty) return;

    final targetCol = _workingCollections
        .where((c) => c.id == targetCollectionId)
        .firstOrNull;
    if (targetCol == null) return;

    final now = DateTime.now().toUtc();
    var nextOrder = _nextItemOrderInCollection(targetCollectionId);
    final sourceCols = <String>{};

    _workingItems = _workingItems.map((item) {
      if (!idSet.contains(item.id) ||
          item.section != targetCol.section ||
          item.collectionId == targetCollectionId) {
        return item;
      }
      sourceCols.add(item.collectionId);
      return item.copyWith(
        collectionId: targetCollectionId,
        order: nextOrder++,
        updatedAt: now,
      );
    }).toList();

    for (final colId in sourceCols) {
      _normalizeItemOrders(colId);
    }
    _selectedItemIds.removeAll(idSet);
    notifyListeners();
  }

  CleanupAnalysis analyzeCleanup(BookmarkSection section) {
    return _cleanupService.analyze(
      section: section,
      collections: _workingCollections,
      items: _workingItems,
      selectedCollectionId: _selectedCollectionIds[section],
    );
  }

  void selectItemsByIds(Iterable<String> itemIds) {
    final existing = _workingItems.map((i) => i.id).toSet();
    _selectedItemIds
      ..clear()
      ..addAll(itemIds.where(existing.contains));
    notifyListeners();
  }

  int runCleanupAction(BookmarkSection section, CleanupActionId actionId) {
    final analysis = analyzeCleanup(section);
    final now = DateTime.now().toUtc();

    switch (actionId) {
      case CleanupActionId.removeUnavailableVideos:
        final count = analysis.unavailableVideoIds.length;
        if (count == 0) return 0;
        deleteItems(analysis.unavailableVideoIds);
        return count;

      case CleanupActionId.removeDuplicateItems:
        final count = analysis.duplicateItemIds.length;
        if (count == 0) return 0;
        deleteItems(analysis.duplicateItemIds);
        return count;

      case CleanupActionId.removeEmptyCollections:
        final removeIds = analysis.emptyCollectionIds.toSet();
        if (removeIds.isEmpty) return 0;
        _workingCollections = _workingCollections
            .where((c) => !removeIds.contains(c.id))
            .toList();
        _collapsedCollectionIds.removeAll(removeIds);
        if (removeIds.contains(_selectedCollectionIds[section])) {
          _selectedCollectionIds[section] = null;
        }
        _normalizeCollectionOrders(section);
        notifyListeners();
        return removeIds.length;

      case CleanupActionId.mergeDuplicateCollections:
        if (analysis.duplicateCollectionGroups.isEmpty) return 0;
        final dupToKeep = <String, String>{};
        analysis.duplicateCollectionGroups.forEach((keepId, dupIds) {
          for (final dupId in dupIds) {
            dupToKeep[dupId] = keepId;
          }
        });

        // Re-parent any child folders under merged collections to the kept folder.
        _workingCollections = _workingCollections
            .where((c) => !dupToKeep.containsKey(c.id))
            .map((c) {
              final nextParent = c.parentId != null
                  ? (dupToKeep[c.parentId!] ?? c.parentId)
                  : null;
              return nextParent == c.parentId
                  ? c
                  : c.copyWith(parentId: nextParent, updatedAt: now);
            })
            .toList();

        // Keep canonical items in each target folder and drop duplicates moved in.
        final seenKeysByTarget = <String, Set<String>>{};
        final nextOrderByTarget = <String, int>{};
        for (final keepId in analysis.duplicateCollectionGroups.keys) {
          final existingInKeep = _workingItems
              .where((i) => i.collectionId == keepId)
              .toList();
          seenKeysByTarget[keepId] = existingInKeep
              .map(WorkspaceCleanupService.canonicalDedupeKey)
              .toSet();
          nextOrderByTarget[keepId] = _nextItemOrderInCollection(keepId);
        }

        final updatedItems = <BookmarkItem>[];
        for (final item in _workingItems) {
          final targetKeepId = dupToKeep[item.collectionId];
          if (targetKeepId == null) {
            updatedItems.add(item);
            continue;
          }
          final seenKeys = seenKeysByTarget[targetKeepId]!;
          final dedupeKey = WorkspaceCleanupService.canonicalDedupeKey(item);
          if (!seenKeys.add(dedupeKey)) {
            _selectedItemIds.remove(item.id);
            continue;
          }
          final nextOrder = nextOrderByTarget[targetKeepId]!;
          nextOrderByTarget[targetKeepId] = nextOrder + 1;
          updatedItems.add(
            item.copyWith(
              collectionId: targetKeepId,
              order: nextOrder,
              updatedAt: now,
            ),
          );
        }
        _workingItems = updatedItems;
        _collapsedCollectionIds.removeAll(dupToKeep.keys);
        final selected = _selectedCollectionIds[section];
        if (selected != null && dupToKeep.containsKey(selected)) {
          _selectedCollectionIds[section] = dupToKeep[selected];
        }
        _normalizeCollectionOrders(section);
        for (final keepId in analysis.duplicateCollectionGroups.keys) {
          _normalizeItemOrders(keepId);
        }
        notifyListeners();
        return dupToKeep.length;

      case CleanupActionId.cleanTrackingUrls:
        if (analysis.cleanableUrls.isEmpty) return 0;
        _workingItems = _workingItems.map((item) {
          final cleaned = analysis.cleanableUrls[item.id];
          if (cleaned == null) return item;
          var nextSubtitle = item.subtitle;
          if (section == BookmarkSection.chrome) {
            final currentHost = UrlUtils.extractHost(item.url);
            if (nextSubtitle.isEmpty || nextSubtitle == currentHost) {
              nextSubtitle = UrlUtils.extractHost(cleaned);
            }
          }
          return item.copyWith(
            url: cleaned,
            subtitle: nextSubtitle,
            updatedAt: now,
          );
        }).toList();
        notifyListeners();
        return analysis.cleanableUrls.length;

      case CleanupActionId.upgradeHttpToHttps:
        if (analysis.upgradableHttpUrls.isEmpty) return 0;
        _workingItems = _workingItems.map((item) {
          final upgraded = analysis.upgradableHttpUrls[item.id];
          if (upgraded == null) return item;
          return item.copyWith(url: upgraded, updatedAt: now);
        }).toList();
        notifyListeners();
        return analysis.upgradableHttpUrls.length;

      case CleanupActionId.sortBySourceAndLock:
        if (analysis.sortableItemCount == 0) return 0;
        final selectedCol = _selectedCollectionIds[section];
        final targetCols = collectionsFor(section)
            .where((c) => selectedCol == null || c.id == selectedCol)
            .toList();
        final orderMap = <String, int>{};
        var affected = 0;

        for (final col in targetCols) {
          final colItems =
              _workingItems.where((i) => i.collectionId == col.id).toList()
                ..sort((a, b) => a.order.compareTo(b.order));
          if (colItems.length < 2) continue;
          final sorted = WorkspaceCleanupService.sortedCollectionItems(
            colItems,
            section: section,
          );
          var differs = false;
          for (var i = 0; i < colItems.length; i++) {
            if (colItems[i].id != sorted[i].id) {
              differs = true;
              break;
            }
          }
          if (!differs) continue;
          affected += colItems.length;
          for (var i = 0; i < sorted.length; i++) {
            orderMap[sorted[i].id] = i;
          }
        }
        if (affected == 0) return 0;
        _workingItems = _workingItems.map((item) {
          final newOrder = orderMap[item.id];
          return newOrder == null
              ? item
              : item.copyWith(order: newOrder, updatedAt: now);
        }).toList();
        _sortModes[section] = BookmarkSort.manual;
        notifyListeners();
        return affected;
    }
  }

  int mergeCollections({
    required BookmarkSection section,
    required List<String> sourceCollectionIds,
    required String targetCollectionId,
    bool deleteSources = true,
  }) {
    final targetCol = _workingCollections
        .where((c) => c.section == section && c.id == targetCollectionId)
        .firstOrNull;
    if (targetCol == null) return 0;

    final sectionColMap = <String, BookmarkCollection>{
      for (final c in _workingCollections)
        if (c.section == section) c.id: c,
    };

    final validSourceIds = <String>{};
    for (final id in sourceCollectionIds) {
      if (id != targetCollectionId && sectionColMap.containsKey(id)) {
        validSourceIds.add(id);
      }
    }
    if (validSourceIds.isEmpty) return 0;

    final now = DateTime.now().toUtc();
    final deletableSourceIds = deleteSources
        ? validSourceIds.where((id) {
            final col = sectionColMap[id]!;
            return !col.isPinnedSystemCollection &&
                !WorkspaceCleanupService.isProtectedChromeRoot(col);
          }).toSet()
        : <String>{};

    // Determine safe fallback parent for target if one of its ancestors is deleted.
    String? safeTargetParentId = targetCol.parentId;
    final seenTargetAncestors = <String>{targetCollectionId};
    while (safeTargetParentId != null &&
        deletableSourceIds.contains(safeTargetParentId)) {
      if (!seenTargetAncestors.add(safeTargetParentId)) {
        safeTargetParentId = null;
        break;
      }
      safeTargetParentId = sectionColMap[safeTargetParentId]?.parentId;
    }

    if (deletableSourceIds.isNotEmpty) {
      _workingCollections = _workingCollections
          .where((c) => !deletableSourceIds.contains(c.id))
          .map((c) {
            if (c.section != section) return c;
            if (c.id == targetCollectionId) {
              if (safeTargetParentId == c.parentId) return c;
              return c.copyWith(
                parentId: safeTargetParentId,
                clearParentId: safeTargetParentId == null,
                updatedAt: now,
              );
            }
            if (c.parentId != null && deletableSourceIds.contains(c.parentId)) {
              return c.copyWith(parentId: targetCollectionId, updatedAt: now);
            }
            return c;
          })
          .toList();
      _collapsedCollectionIds.removeAll(deletableSourceIds);
    }

    final seenKeys = _workingItems
        .where((i) => i.collectionId == targetCollectionId)
        .map(WorkspaceCleanupService.canonicalDedupeKey)
        .toSet();
    var nextOrder = _nextItemOrderInCollection(targetCollectionId);

    final colOrderById = <String, int>{
      for (final c in collectionsFor(section)) c.id: c.order,
    };
    final sourceItems =
        _workingItems
            .where((i) => validSourceIds.contains(i.collectionId))
            .toList()
          ..sort((a, b) {
            final colCmp = (colOrderById[a.collectionId] ?? 0).compareTo(
              colOrderById[b.collectionId] ?? 0,
            );
            return colCmp != 0 ? colCmp : a.order.compareTo(b.order);
          });

    if (deleteSources) {
      final dropIds = <String>{};
      final remappedById = <String, BookmarkItem>{};
      for (final item in sourceItems) {
        final key = WorkspaceCleanupService.canonicalDedupeKey(item);
        if (!seenKeys.add(key)) {
          dropIds.add(item.id);
        } else {
          remappedById[item.id] = item.copyWith(
            collectionId: targetCollectionId,
            order: nextOrder++,
            updatedAt: now,
          );
        }
      }
      _workingItems = _workingItems
          .where((i) => !dropIds.contains(i.id))
          .map((i) => remappedById[i.id] ?? i)
          .toList();
    } else {
      final copied = <BookmarkItem>[];
      for (final item in sourceItems) {
        final key = WorkspaceCleanupService.canonicalDedupeKey(item);
        if (!seenKeys.add(key)) continue;
        copied.add(
          item.copyWith(
            id: 'item_${section.name}_${now.microsecondsSinceEpoch}_${++_localIdCounter}',
            collectionId: targetCollectionId,
            order: nextOrder++,
            clearExternalId: true,
            updatedAt: now,
          ),
        );
      }
      if (copied.isNotEmpty) {
        _workingItems = <BookmarkItem>[..._workingItems, ...copied];
      }
    }

    _selectedItemIds.clear();
    selectCollection(section, targetCollectionId);
    _normalizeCollectionOrders(section);
    _normalizeItemOrders(targetCollectionId);
    notifyListeners();
    return validSourceIds.length;
  }

  Future<List<YouTubeSubscription>> loadYouTubeSubscriptions({
    required bool isDemo,
    void Function(int checked, int total)? onProgress,
  }) async {
    if (isDemo) {
      _demoSubscriptions ??= const DemoWorkspaceService()
          .buildDemoSubscriptions();
      final list = List<YouTubeSubscription>.from(_demoSubscriptions!);
      onProgress?.call(list.length, list.length);
      return list;
    }
    return _youtubeApi.fetchSubscriptionsWithLastUpload(onProgress: onProgress);
  }

  Future<({int removed, List<String> errors})> unsubscribeYouTubeChannels({
    required bool isDemo,
    required List<YouTubeSubscription> subscriptions,
    void Function(int done, int total)? onProgress,
  }) async {
    if (subscriptions.isEmpty) {
      return (removed: 0, errors: const <String>[]);
    }

    final total = subscriptions.length;
    if (isDemo) {
      final removeIds = subscriptions.map((s) => s.subscriptionId).toSet();
      _demoSubscriptions = (_demoSubscriptions ?? <YouTubeSubscription>[])
          .where((s) => !removeIds.contains(s.subscriptionId))
          .toList();
      onProgress?.call(total, total);
      return (removed: subscriptions.length, errors: const <String>[]);
    }

    var removed = 0;
    var done = 0;
    final errors = <String>[];
    for (final sub in subscriptions) {
      try {
        await _youtubeApi.deleteSubscription(sub.subscriptionId);
        removed++;
      } catch (e) {
        errors.add('${sub.channelTitle}: $e');
      }
      done++;
      onProgress?.call(done, total);
    }
    return (removed: removed, errors: errors);
  }

  void mergeImported({
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    bool replaceSection = false,
  }) {
    if (replaceSection) {
      _workingCollections = _workingCollections
          .where((c) => c.section != section)
          .toList();
      _workingItems = _workingItems.where((i) => i.section != section).toList();
      _selectedCollectionIds[section] = null;
    }

    final existingColIds = _workingCollections.map((c) => c.id).toSet();
    final existingItemIds = _workingItems.map((i) => i.id).toSet();
    final now = DateTime.now().toUtc();

    final colIdRemap = <String, String>{};
    var colOrder = _workingCollections
        .where((c) => c.section == section)
        .length;

    final newCols = <BookmarkCollection>[];
    for (final col in collections) {
      var targetId = col.id;
      if (existingColIds.contains(targetId)) {
        targetId = '${col.id}_${now.microsecondsSinceEpoch}_${newCols.length}';
      }
      colIdRemap[col.id] = targetId;
      existingColIds.add(targetId);
      newCols.add(
        col.copyWith(
          id: targetId,
          parentId: col.parentId != null ? colIdRemap[col.parentId!] : null,
          order: colOrder++,
        ),
      );
    }

    final newItems = <BookmarkItem>[];
    for (final item in items) {
      final mappedColId = colIdRemap[item.collectionId] ?? item.collectionId;
      var targetId = item.id;
      if (existingItemIds.contains(targetId)) {
        targetId =
            '${item.id}_${now.microsecondsSinceEpoch}_${newItems.length}';
      }
      existingItemIds.add(targetId);
      newItems.add(item.copyWith(id: targetId, collectionId: mappedColId));
    }

    _workingCollections = <BookmarkCollection>[
      ..._workingCollections,
      ...newCols,
    ];
    _workingItems = <BookmarkItem>[..._workingItems, ...newItems];
    if (section == BookmarkSection.youtube &&
        _selectedCollectionIds[BookmarkSection.youtube] ==
            virtualWatchLaterId) {
      final importedWatchLater = newCols
          .where((c) => c.isWatchLater)
          .firstOrNull;
      if (importedWatchLater != null) {
        _selectedCollectionIds[BookmarkSection.youtube] = importedWatchLater.id;
      }
    }
    notifyListeners();
  }

  Future<({int collections, int items})> importChromeProfileFile(
    String path, {
    bool replaceExisting = true,
  }) async {
    final raw = await _chromeReader.readProfileFile(path);
    final parsed = _chromeParser.parseChromeJson(raw);
    _originalChromeJson = raw;
    mergeImported(
      section: BookmarkSection.chrome,
      collections: parsed.collections,
      items: parsed.items,
      replaceSection: replaceExisting,
    );
    return (collections: parsed.collections.length, items: parsed.items.length);
  }

  // --- Save & Sync / Cancel ---

  void cancelChanges([BookmarkSection? section]) {
    if (section == null) {
      _workingCollections = List<BookmarkCollection>.from(
        _committedCollections,
      );
      _workingItems = List<BookmarkItem>.from(_committedItems);
      _selectedItemIds.clear();
      for (final sec in BookmarkSection.values) {
        final selected = _selectedCollectionIds[sec];
        if (selected != null &&
            _workingCollections.every((c) => c.id != selected)) {
          _selectedCollectionIds[sec] = null;
        }
      }
    } else {
      _workingCollections = <BookmarkCollection>[
        ..._workingCollections.where((c) => c.section != section),
        ..._committedCollections.where((c) => c.section == section),
      ];
      _workingItems = <BookmarkItem>[
        ..._workingItems.where((i) => i.section != section),
        ..._committedItems.where((i) => i.section == section),
      ];
      final selected = _selectedCollectionIds[section];
      if (selected != null &&
          _workingCollections.every((c) => c.id != selected)) {
        _selectedCollectionIds[section] = null;
      }
      final removedIds = _selectedItemIds
          .where(
            (id) =>
                _workingItems.every((i) => i.id != id) ||
                _workingItems.where((i) => i.id == id).firstOrNull?.section ==
                    section,
          )
          .toList();
      _selectedItemIds.removeAll(removedIds);
    }
    _syncError = null;
    notifyListeners();
  }

  Future<void> saveAndSync(
    BookmarkSection section, {
    required AuthUser user,
  }) async {
    final diff = diffFor(section);
    if (diff.isEmpty) return;

    _isSyncing = true;
    _syncError = null;
    notifyListeners();

    try {
      if (!user.isDemo) {
        if (section == BookmarkSection.youtube) {
          await _syncYouTubeDiff(diff);
        } else if (section == BookmarkSection.chrome &&
            user.chromeProfilePath != null &&
            user.chromeProfilePath!.isNotEmpty) {
          final updatedJson = _chromeParser.serializeChromeJson(
            collections: _workingCollections,
            items: _workingItems,
            originalJson: _originalChromeJson,
          );
          await _chromeReader.writeProfileFileWithBackup(
            user.chromeProfilePath!,
            updatedJson,
          );
          _originalChromeJson = updatedJson;
        }
      }

      _promoteSectionToCommitted(section);
    } catch (e) {
      _syncError = e.toString();
      rethrow;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> reloadFromSource({
    required AuthUser user,
    required BookmarkSection section,
  }) async {
    _isSyncing = true;
    _syncError = null;
    notifyListeners();
    try {
      if (user.isDemo) {
        cancelChanges(section);
        return;
      }

      if (section == BookmarkSection.youtube) {
        final loaded = await _youtubeApi.fetchAllPlaylistsAndItems();
        _replaceSectionBothSnapshots(
          section: BookmarkSection.youtube,
          collections: loaded.collections,
          items: loaded.items,
        );
      } else if (section == BookmarkSection.chrome &&
          user.chromeProfilePath != null &&
          user.chromeProfilePath!.isNotEmpty) {
        final raw = await _chromeReader.readProfileFile(
          user.chromeProfilePath!,
        );
        final parsed = _chromeParser.parseChromeJson(raw);
        _originalChromeJson = raw;
        _replaceSectionBothSnapshots(
          section: BookmarkSection.chrome,
          collections: parsed.collections,
          items: parsed.items,
        );
      }
    } catch (e) {
      _syncError = e.toString();
      rethrow;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncYouTubeDiff(WorkspaceDiff diff) async {
    final createdRemotePlaylistIds = <String, String>{};

    // 1. Create new playlists
    for (final col in diff.addedCollections) {
      final remoteId = await _youtubeApi.createPlaylist(
        title: col.title,
        description: col.description,
      );
      createdRemotePlaylistIds[col.id] = remoteId;
      _workingCollections = _workingCollections
          .map((c) => c.id == col.id ? c.copyWith(externalId: remoteId) : c)
          .toList();
    }

    // 2. Update renamed/edited playlists
    for (final col in diff.updatedCollections) {
      final remoteId = col.externalId;
      if (remoteId != null && remoteId.isNotEmpty) {
        await _youtubeApi.updatePlaylist(
          playlistId: remoteId,
          title: col.title,
          description: col.description,
        );
      }
    }

    String? resolveRemotePlaylistId(String localCollectionId) {
      final mapped = createdRemotePlaylistIds[localCollectionId];
      if (mapped != null) return mapped;
      return _workingCollections
          .where((c) => c.id == localCollectionId)
          .firstOrNull
          ?.externalId;
    }

    // 3. Delete removed items
    for (final item in diff.deletedItems) {
      final playlistItemId = item.externalId;
      if (playlistItemId != null && playlistItemId.isNotEmpty) {
        await _youtubeApi.deletePlaylistItem(playlistItemId);
      }
    }

    // 4. Moved items: insert in target playlist, delete old playlistItem
    for (final item in diff.movedItems) {
      final targetRemotePlaylistId = resolveRemotePlaylistId(item.collectionId);
      final videoId = UrlUtils.extractYouTubeVideoId(item.url);
      if (targetRemotePlaylistId != null && videoId != null) {
        final newExternalId = await _youtubeApi.addVideoToPlaylist(
          playlistId: targetRemotePlaylistId,
          videoId: videoId,
          position: item.order,
        );
        if (item.externalId != null && item.externalId!.isNotEmpty) {
          await _youtubeApi.deletePlaylistItem(item.externalId!);
        }
        _workingItems = _workingItems
            .map(
              (i) =>
                  i.id == item.id ? i.copyWith(externalId: newExternalId) : i,
            )
            .toList();
      }
    }

    // 5. Added items
    for (final item in diff.addedItems) {
      final targetRemotePlaylistId = resolveRemotePlaylistId(item.collectionId);
      final videoId = UrlUtils.extractYouTubeVideoId(item.url);
      if (targetRemotePlaylistId != null && videoId != null) {
        final newExternalId = await _youtubeApi.addVideoToPlaylist(
          playlistId: targetRemotePlaylistId,
          videoId: videoId,
          position: item.order,
        );
        _workingItems = _workingItems
            .map(
              (i) =>
                  i.id == item.id ? i.copyWith(externalId: newExternalId) : i,
            )
            .toList();
      }
    }

    // 6. Reordered items
    for (final item in diff.reorderedItems) {
      final targetRemotePlaylistId = resolveRemotePlaylistId(item.collectionId);
      final videoId = UrlUtils.extractYouTubeVideoId(item.url);
      if (targetRemotePlaylistId != null &&
          videoId != null &&
          item.externalId != null &&
          item.externalId!.isNotEmpty) {
        await _youtubeApi.updatePlaylistItemPosition(
          playlistItemId: item.externalId!,
          playlistId: targetRemotePlaylistId,
          videoId: videoId,
          position: item.order,
        );
      }
    }

    // 7. Delete removed playlists last
    for (final col in diff.deletedCollections) {
      final remoteId = col.externalId;
      if (remoteId != null && remoteId.isNotEmpty) {
        await _youtubeApi.deletePlaylist(remoteId);
      }
    }
  }

  void _promoteSectionToCommitted(BookmarkSection section) {
    _committedCollections = <BookmarkCollection>[
      ..._committedCollections.where((c) => c.section != section),
      ..._workingCollections.where((c) => c.section == section),
    ];
    _committedItems = <BookmarkItem>[
      ..._committedItems.where((i) => i.section != section),
      ..._workingItems.where((i) => i.section == section),
    ];
  }

  void _replaceSectionBothSnapshots({
    required BookmarkSection section,
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
  }) {
    _committedCollections = <BookmarkCollection>[
      ..._committedCollections.where((c) => c.section != section),
      ...collections,
    ];
    _committedItems = <BookmarkItem>[
      ..._committedItems.where((i) => i.section != section),
      ...items,
    ];
    _workingCollections = List<BookmarkCollection>.from(_committedCollections);
    _workingItems = List<BookmarkItem>.from(_committedItems);
    _selectedCollectionIds[section] = null;
    _selectedItemIds.clear();
  }

  int _nextItemOrderInCollection(String collectionId) {
    final existing = _workingItems.where((i) => i.collectionId == collectionId);
    if (existing.isEmpty) return 0;
    return existing.map((i) => i.order).reduce((a, b) => a > b ? a : b) + 1;
  }

  void _normalizeCollectionOrders(BookmarkSection section) {
    final cols = collectionsFor(section);
    final orderMap = <String, int>{
      for (var i = 0; i < cols.length; i++) cols[i].id: i,
    };
    _workingCollections = _workingCollections.map((c) {
      final order = orderMap[c.id];
      return order == null ? c : c.copyWith(order: order);
    }).toList();
  }

  void _normalizeItemOrders(String collectionId) {
    final items =
        _workingItems.where((i) => i.collectionId == collectionId).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final orderMap = <String, int>{
      for (var i = 0; i < items.length; i++) items[i].id: i,
    };
    _workingItems = _workingItems.map((i) {
      final order = orderMap[i.id];
      return order == null ? i : i.copyWith(order: order);
    }).toList();
  }
}
