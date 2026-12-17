import 'package:material_ui/material_ui.dart';

import '../api/youtube_api.dart';
import '../generated/l10n.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/bookmark_sort.dart';
import '../models/collection_sort.dart';
import '../models/workspace_diff.dart';
import '../models/workspace_stats.dart';
import '../models/youtube_subscription.dart';
import '../services/account_capability_service.dart';
import '../services/chrome_bookmark_parser.dart';
import '../services/chrome_local_reader.dart';
import '../services/demo_workspace_service.dart';
import '../services/workspace_cleanup_service.dart';
import '../services/workspace_diff_service.dart';
import '../services/workspace_collections.dart';
import '../services/workspace_draft.dart';
import '../services/workspace_index.dart';
import '../services/workspace_sync_service.dart';
import '../utils/url_utils.dart';

class WorkspaceFocusRequest {
  const WorkspaceFocusRequest({
    required this.id,
    required this.section,
    this.collectionId,
    this.itemId,
  });

  final int id;
  final BookmarkSection section;
  final String? collectionId;
  final String? itemId;
}

class WorkspaceReconcileResult {
  const WorkspaceReconcileResult({
    required this.hasChanges,
    required this.collectionsChanged,
    required this.itemsChanged,
    required this.hasDeferredConflict,
  });

  final bool hasChanges;
  final int collectionsChanged;
  final int itemsChanged;
  final bool hasDeferredConflict;
}

class _VisibleItemsCacheEntry {
  const _VisibleItemsCacheEntry({
    required this.workingRevision,
    required this.selectedCollectionId,
    required this.query,
    required this.sortMode,
    required this.items,
  });

  final int workingRevision;
  final String? selectedCollectionId;
  final String query;
  final BookmarkSort sortMode;
  final List<BookmarkItem> items;
}

class _StatsCacheEntry {
  const _StatsCacheEntry({
    required this.workingRevision,
    required this.selectedCollectionId,
    required this.query,
    required this.sortMode,
    required this.stats,
  });

  final int workingRevision;
  final String? selectedCollectionId;
  final String query;
  final BookmarkSort sortMode;
  final WorkspaceStats stats;
}

class _CleanupCacheEntry {
  const _CleanupCacheEntry({
    required this.workingRevision,
    required this.selectedCollectionId,
    required this.analysis,
  });

  final int workingRevision;
  final String? selectedCollectionId;
  final CleanupAnalysis analysis;
}

class _RegularCollectionsCacheEntry {
  const _RegularCollectionsCacheEntry({
    required this.workingRevision,
    required this.collapsedRevision,
    required this.sortMode,
    required this.collections,
  });

  final int workingRevision;
  final int collapsedRevision;
  final CollectionSort sortMode;
  final List<BookmarkCollection> collections;
}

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
       _draft = WorkspaceDraft(diffService),
       _cleanupService = cleanupService;

  final YouTubeApi _youtubeApi;
  final ChromeLocalReader _chromeReader;
  final ChromeBookmarkParser _chromeParser;
  final WorkspaceCleanupService _cleanupService;
  final WorkspaceDraft _draft;
  late final _collections = WorkspaceCollections(_draft);
  late final _sync = WorkspaceSyncService(
    _youtubeApi,
    _chromeReader,
    _chromeParser,
    _draft,
  );

  ChromeProfileFile? get pendingChromeProfile =>
      _draft.pendingChromeProfile?.profile;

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
  final Map<BookmarkSection, CollectionSort> _collectionSortModes =
      <BookmarkSection, CollectionSort>{
        BookmarkSection.youtube: CollectionSort.manual,
        BookmarkSection.chrome: CollectionSort.manual,
      };
  final Map<BookmarkSection, String> _searchQueries = <BookmarkSection, String>{
    BookmarkSection.youtube: '',
    BookmarkSection.chrome: '',
  };

  final Set<String> _selectedItemIds = <String>{};
  final Set<String> _collapsedCollectionIds = <String>{};
  bool _includeLikedInAllItems = true;
  bool _isSyncing = false;
  int _workspaceGeneration = 0;
  final _syncErrors = <BookmarkSection, String>{};
  List<YouTubeSubscription>? _demoSubscriptions;

  int _workingRevision = 0;
  int _collapsedRevision = 0;
  int _focusRequestCounter = 0;
  WorkspaceFocusRequest? _pendingFocusRequest;
  String? _highlightedCollectionId;
  String? _highlightedItemId;
  final Map<BookmarkSection, _VisibleItemsCacheEntry> _visibleItemsCache =
      <BookmarkSection, _VisibleItemsCacheEntry>{};
  final Map<BookmarkSection, _StatsCacheEntry> _statsCache =
      <BookmarkSection, _StatsCacheEntry>{};
  final Map<BookmarkSection, _CleanupCacheEntry> _cleanupCache =
      <BookmarkSection, _CleanupCacheEntry>{};
  final Map<BookmarkSection, _RegularCollectionsCacheEntry>
  _regularVisibleCollectionsCache =
      <BookmarkSection, _RegularCollectionsCacheEntry>{};

  WorkspaceIndex get _index => _draft.index;

  void _markWorkingChanged() {
    _workingRevision++;
    _visibleItemsCache.clear();
    _statsCache.clear();
    _cleanupCache.clear();
    _regularVisibleCollectionsCache.clear();
  }

  bool get isSyncing => _isSyncing;
  String? get syncError => _syncErrors.values.lastOrNull;
  String? syncErrorFor(BookmarkSection section) => _syncErrors[section];
  Set<String> get selectedItemIds => Set<String>.unmodifiable(_selectedItemIds);
  Set<String> selectedItemIdsFor(BookmarkSection section) => {
    if (_selectedItemIds.isNotEmpty)
      for (final item in allItemsForSection(section))
        if (_selectedItemIds.contains(item.id)) item.id,
  };

  WorkspaceFocusRequest? get pendingFocusRequest => _pendingFocusRequest;
  String? get highlightedCollectionId => _highlightedCollectionId;
  String? get highlightedItemId => _highlightedItemId;
  List<BookmarkCollection> get committedCollections =>
      _draft.committedCollections;
  List<BookmarkItem> get committedItems => _draft.committedItems;
  List<BookmarkCollection> get workingCollections => _draft.collections;
  List<BookmarkItem> get workingItems => _draft.items;

  String? selectedCollectionId(BookmarkSection section) =>
      _selectedCollectionIds[section];

  bool hasRealWatchLaterCollection() => _draft.collections.any(
    (c) => c.section == BookmarkSection.youtube && c.isWatchLater,
  );

  bool get isVirtualWatchLaterSelected =>
      _selectedCollectionIds[BookmarkSection.youtube] == virtualWatchLaterId &&
      !hasRealWatchLaterCollection();

  bool get includeLikedInAllItems => _includeLikedInAllItems;

  bool get hasLikedCollection => _draft.collections.any(
    (c) => c.section == BookmarkSection.youtube && c.isLikedVideos,
  );

  Set<String> _likedYouTubeCollectionIds() => <String>{
    for (final c in collectionsFor(BookmarkSection.youtube))
      if (c.isLikedVideos) c.id,
  };

  bool _shouldExcludeLiked(BookmarkSection section, String? selectedCol) =>
      section == BookmarkSection.youtube &&
      selectedCol == null &&
      !_includeLikedInAllItems;

  void setIncludeLikedInAllItems(bool include) {
    if (_includeLikedInAllItems == include) return;
    _includeLikedInAllItems = include;
    if (!include && _selectedCollectionIds[BookmarkSection.youtube] == null) {
      final likedIds = _likedYouTubeCollectionIds();
      if (likedIds.isNotEmpty && _selectedItemIds.isNotEmpty) {
        final hiddenIds = <String>{
          for (final item in allItemsForSection(BookmarkSection.youtube))
            if (likedIds.contains(item.collectionId)) item.id,
        };
        _selectedItemIds.removeAll(hiddenIds);
      }
    }
    _visibleItemsCache.remove(BookmarkSection.youtube);
    _statsCache.remove(BookmarkSection.youtube);
    _cleanupCache.remove(BookmarkSection.youtube);
    notifyListeners();
  }

  void toggleIncludeLikedInAllItems() =>
      setIncludeLikedInAllItems(!_includeLikedInAllItems);

  BookmarkSort sortMode(BookmarkSection section) =>
      _sortModes[section] ?? BookmarkSort.manual;

  CollectionSort collectionSortMode(BookmarkSection section) =>
      _collectionSortModes[section] ?? CollectionSort.manual;

  bool canReorderCollections(
    BookmarkSection section, {
    bool isFiltering = false,
  }) => !isFiltering && collectionSortMode(section) == CollectionSort.manual;

  String searchQuery(BookmarkSection section) => _searchQueries[section] ?? '';

  WorkspaceDiff diffFor(BookmarkSection section) => _draft.diffFor(section);

  bool hasPendingChangesFor(BookmarkSection section) =>
      _draft.hasChanges(section);

  bool get hasAnyPendingChanges =>
      hasPendingChangesFor(BookmarkSection.youtube) ||
      hasPendingChangesFor(BookmarkSection.chrome);

  void loadInitialSnapshot({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
    String? originalChromeJson,
  }) {
    _workspaceGeneration++;
    _sync.reset();
    _draft.reset(collections, items, originalChromeJson);
    _isSyncing = false;
    _selectedCollectionIds[BookmarkSection.youtube] = null;
    _selectedCollectionIds[BookmarkSection.chrome] = null;
    _searchQueries[BookmarkSection.youtube] = '';
    _searchQueries[BookmarkSection.chrome] = '';
    _selectedItemIds.clear();
    _collapsedCollectionIds.clear();
    _demoSubscriptions = null;
    _syncErrors.clear();
    _highlightedCollectionId = null;
    _highlightedItemId = null;
    _pendingFocusRequest = null;
    _markWorkingChanged();
    notifyListeners();
  }

  void clearWorkspace() =>
      loadInitialSnapshot(collections: const [], items: const []);

  void applyCapabilityResult(CapabilityProbeResult result) {
    loadInitialSnapshot(
      collections: result.collections,
      items: result.items,
      originalChromeJson: result.originalChromeJson,
    );
  }

  List<BookmarkCollection> collectionsFor(BookmarkSection section) {
    return _index.orderedCollectionsBySection[section] ??
        const <BookmarkCollection>[];
  }

  Map<String, String> collectionTitlesFor(BookmarkSection section) {
    return _index.collectionTitlesBySection[section] ??
        const <String, String>{};
  }

  int collectionDepth(BookmarkCollection collection) {
    return _index.collectionDepthById[collection.id] ?? 0;
  }

  int itemCountForCollection(String collectionId) {
    return _index.directItemCountByCollectionId[collectionId] ?? 0;
  }

  bool isCollectionCollapsed(String collectionId) =>
      _collapsedCollectionIds.contains(collectionId);

  bool hasChildCollections(String collectionId) =>
      _index.parentCollectionIds.contains(collectionId);

  bool hasAnyExpandableCollections(BookmarkSection section) =>
      _index.expandableSections.contains(section);

  bool areAllCollapsibleCollapsed(BookmarkSection section) {
    final ordered = collectionsFor(section);
    var hasParent = false;
    for (final col in ordered) {
      if (_index.parentCollectionIds.contains(col.id)) {
        hasParent = true;
        if (!_collapsedCollectionIds.contains(col.id)) return false;
      }
    }
    return hasParent;
  }

  List<BookmarkCollection> visibleCollectionsFor(BookmarkSection section) {
    final ordered = collectionsFor(section);
    if (_collapsedCollectionIds.isEmpty) return ordered;

    final byId = _index.collectionById;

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
    return _index.pinnedCollectionsBySection[section] ??
        const <BookmarkCollection>[];
  }

  List<BookmarkCollection> regularVisibleCollectionsFor(
    BookmarkSection section,
  ) {
    final mode = collectionSortMode(section);
    final cached = _regularVisibleCollectionsCache[section];
    if (cached != null &&
        cached.workingRevision == _workingRevision &&
        cached.collapsedRevision == _collapsedRevision &&
        cached.sortMode == mode) {
      return cached.collections;
    }

    final sorted = _sortedCollectionsForMode(section, mode);
    final byId = _index.collectionById;
    final hasCollapsed = _collapsedCollectionIds.isNotEmpty;

    bool hasCollapsedAncestor(BookmarkCollection col) {
      if (!hasCollapsed) return false;
      var parentId = col.parentId;
      final seen = <String>{col.id};
      while (parentId != null) {
        if (!seen.add(parentId)) break;
        if (_collapsedCollectionIds.contains(parentId)) return true;
        parentId = byId[parentId]?.parentId;
      }
      return false;
    }

    final result = List<BookmarkCollection>.unmodifiable(
      sorted.where(
        (c) => !c.isPinnedSystemCollection && !hasCollapsedAncestor(c),
      ),
    );
    _regularVisibleCollectionsCache[section] = _RegularCollectionsCacheEntry(
      workingRevision: _workingRevision,
      collapsedRevision: _collapsedRevision,
      sortMode: mode,
      collections: result,
    );
    return result;
  }

  List<BookmarkCollection> filteredRegularCollectionsFor(
    BookmarkSection section,
    String rawQuery,
  ) {
    final query = rawQuery.trim().toLowerCase();
    final mode = collectionSortMode(section);
    final allRegular = _sortedCollectionsForMode(
      section,
      mode,
    ).where((c) => !c.isPinnedSystemCollection).toList(growable: false);
    if (query.isEmpty) return allRegular;

    final byId = _index.collectionById;
    final lowerTitles = _index.lowerTitleByCollectionId;
    final lowerDescriptions = _index.lowerDescriptionByCollectionId;
    final matchedIds = <String>{};

    for (final col in allRegular) {
      final title = lowerTitles[col.id] ?? col.title.toLowerCase();
      final desc = lowerDescriptions[col.id] ?? col.description.toLowerCase();
      if (!title.contains(query) && !desc.contains(query)) continue;
      matchedIds.add(col.id);

      var parentId = col.parentId;
      final seen = <String>{col.id};
      while (parentId != null) {
        if (!seen.add(parentId)) break;
        matchedIds.add(parentId);
        parentId = byId[parentId]?.parentId;
      }
    }

    return allRegular
        .where((c) => matchedIds.contains(c.id))
        .toList(growable: false);
  }

  List<BookmarkCollection> _sortedCollectionsForMode(
    BookmarkSection section,
    CollectionSort mode,
  ) {
    final base = collectionsFor(section);
    if (mode == CollectionSort.manual || base.length < 2) {
      return base;
    }

    final lowerTitles = _index.lowerTitleByCollectionId;
    final subtreeCounts = _index.subtreeItemCountByCollectionId;
    final subtreeLatestDates = _index.subtreeLatestDateByCollectionId;
    final subtreeLatestPubs = _index.subtreeLatestPublishedByCollectionId;

    int compareDates(DateTime? da, DateTime? db, {required bool newestFirst}) {
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return newestFirst ? db.compareTo(da) : da.compareTo(db);
    }

    int compareCols(BookmarkCollection a, BookmarkCollection b) {
      final ta = lowerTitles[a.id] ?? a.title.toLowerCase();
      final tb = lowerTitles[b.id] ?? b.title.toLowerCase();
      switch (mode) {
        case CollectionSort.manual:
          return a.order.compareTo(b.order);
        case CollectionSort.titleAsc:
          final cmp = ta.compareTo(tb);
          return cmp != 0 ? cmp : a.order.compareTo(b.order);
        case CollectionSort.titleDesc:
          final cmp = tb.compareTo(ta);
          return cmp != 0 ? cmp : a.order.compareTo(b.order);
        case CollectionSort.latestItemDesc:
          final cmp = compareDates(
            subtreeLatestDates[a.id],
            subtreeLatestDates[b.id],
            newestFirst: true,
          );
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.latestItemAsc:
          final cmp = compareDates(
            subtreeLatestDates[a.id],
            subtreeLatestDates[b.id],
            newestFirst: false,
          );
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.latestPublishedDesc:
          final cmp = compareDates(
            subtreeLatestPubs[a.id],
            subtreeLatestPubs[b.id],
            newestFirst: true,
          );
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.itemCountDesc:
          final ca = subtreeCounts[a.id] ?? 0;
          final cb = subtreeCounts[b.id] ?? 0;
          final cmp = cb.compareTo(ca);
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.itemCountAsc:
          final ca = subtreeCounts[a.id] ?? 0;
          final cb = subtreeCounts[b.id] ?? 0;
          final cmp = ca.compareTo(cb);
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.createdDesc:
          final cmp = b.createdAt.compareTo(a.createdAt);
          return cmp != 0 ? cmp : ta.compareTo(tb);
        case CollectionSort.createdAsc:
          final cmp = a.createdAt.compareTo(b.createdAt);
          return cmp != 0 ? cmp : ta.compareTo(tb);
      }
    }

    if (section != BookmarkSection.chrome) {
      return List<BookmarkCollection>.from(base)..sort(compareCols);
    }

    // Preserve Chrome folder hierarchy while sorting siblings at each tree level.
    final byParent = <String?, List<BookmarkCollection>>{};
    for (final col in base) {
      (byParent[col.parentId] ??= <BookmarkCollection>[]).add(col);
    }
    for (final siblings in byParent.values) {
      if (siblings.length > 1) {
        siblings.sort(compareCols);
      }
    }

    final ordered = <BookmarkCollection>[];
    final visited = <String>{};
    void visit(String? parentId) {
      final children = byParent[parentId];
      if (children == null) return;
      for (final col in children) {
        if (visited.add(col.id)) {
          ordered.add(col);
          visit(col.id);
        }
      }
    }

    visit(null);
    final orphans = base.where((c) => !visited.contains(c.id)).toList()
      ..sort(compareCols);
    for (final orphan in orphans) {
      if (visited.add(orphan.id)) {
        ordered.add(orphan);
        visit(orphan.id);
      }
    }
    return ordered;
  }

  int subtreeItemCountForCollection(String collectionId) {
    return _index.subtreeItemCountByCollectionId[collectionId] ?? 0;
  }

  void toggleCollectionCollapsed(String collectionId) {
    if (!_collapsedCollectionIds.add(collectionId)) {
      _collapsedCollectionIds.remove(collectionId);
    }
    _collapsedRevision++;
    notifyListeners();
  }

  void collapseAllCollections(BookmarkSection section) {
    final parentIds = _index.parentCollectionIds;
    var changed = false;
    for (final col in collectionsFor(section)) {
      if (parentIds.contains(col.id) && _collapsedCollectionIds.add(col.id)) {
        changed = true;
      }
    }
    if (!changed) return;
    _collapsedRevision++;
    notifyListeners();
  }

  void expandAllCollections(BookmarkSection section) {
    var changed = false;
    for (final col in collectionsFor(section)) {
      if (_collapsedCollectionIds.remove(col.id)) {
        changed = true;
      }
    }
    if (!changed) return;
    _collapsedRevision++;
    notifyListeners();
  }

  DateTime? latestDateForCollection(String collectionId) {
    return _index.latestDateByCollectionId[collectionId];
  }

  DateTime? subtreeLatestDateForCollection(String collectionId) {
    return _index.subtreeLatestDateByCollectionId[collectionId];
  }

  DateTime? subtreeLatestPublishedForCollection(String collectionId) {
    return _index.subtreeLatestPublishedByCollectionId[collectionId];
  }

  int totalItemsForSection(BookmarkSection section) {
    return _index.totalItemsBySection[section] ?? 0;
  }

  int allItemsCountForSection(BookmarkSection section) {
    final total = totalItemsForSection(section);
    if (section != BookmarkSection.youtube || _includeLikedInAllItems) {
      return total;
    }
    var likedCount = 0;
    for (final col in collectionsFor(BookmarkSection.youtube)) {
      if (col.isLikedVideos) {
        likedCount += itemCountForCollection(col.id);
      }
    }
    return total - likedCount;
  }

  List<BookmarkItem> allItemsForSection(BookmarkSection section) {
    return _index.itemsBySection[section] ?? const <BookmarkItem>[];
  }

  List<BookmarkItem> visibleItems(BookmarkSection section) {
    final selectedCol = _selectedCollectionIds[section];
    final query = (_searchQueries[section] ?? '').trim().toLowerCase();
    final sort = sortMode(section);

    final cached = _visibleItemsCache[section];
    if (cached != null &&
        cached.workingRevision == _workingRevision &&
        cached.selectedCollectionId == selectedCol &&
        cached.query == query &&
        cached.sortMode == sort) {
      return cached.items;
    }

    final source = selectedCol != null
        ? (_index.itemsByCollectionId[selectedCol] ?? const <BookmarkItem>[])
        : (_index.itemsBySection[section] ?? const <BookmarkItem>[]);
    final excludeLiked = _shouldExcludeLiked(section, selectedCol);
    final likedIds = excludeLiked
        ? _likedYouTubeCollectionIds()
        : const <String>{};

    final List<BookmarkItem> filtered;
    if (query.isEmpty) {
      filtered = selectedCol != null
          ? List<BookmarkItem>.from(source)
          : (excludeLiked && likedIds.isNotEmpty
                ? source
                      .where(
                        (i) =>
                            i.section == section &&
                            !likedIds.contains(i.collectionId),
                      )
                      .toList()
                : source.where((i) => i.section == section).toList());
    } else {
      filtered = <BookmarkItem>[];
      for (final item in source) {
        if (item.section != section) continue;
        if (excludeLiked && likedIds.contains(item.collectionId)) continue;
        final matches =
            item.title.toLowerCase().contains(query) ||
            item.url.toLowerCase().contains(query) ||
            item.subtitle.toLowerCase().contains(query) ||
            item.notes.toLowerCase().contains(query) ||
            item.tags.any((t) => t.toLowerCase().contains(query));
        if (matches) {
          filtered.add(item);
        }
      }
    }

    if (filtered.length > 1) {
      switch (sort) {
        case BookmarkSort.manual:
          filtered.sort((a, b) {
            if (selectedCol == null) {
              final colCompare = a.collectionId.compareTo(b.collectionId);
              if (colCompare != 0) return colCompare;
            }
            return a.order.compareTo(b.order);
          });
        case BookmarkSort.dateAddedDesc:
          filtered.sort((a, b) => b.addedAt.compareTo(a.addedAt));
        case BookmarkSort.dateAddedAsc:
          filtered.sort((a, b) => a.addedAt.compareTo(b.addedAt));
        case BookmarkSort.dateUpdatedDesc:
          filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        case BookmarkSort.titleAsc:
        case BookmarkSort.titleDesc:
          final lowerTitles = <String, String>{
            for (final item in filtered) item.id: item.title.toLowerCase(),
          };
          final asc = sort == BookmarkSort.titleAsc;
          filtered.sort((a, b) {
            final ta = lowerTitles[a.id]!;
            final tb = lowerTitles[b.id]!;
            return asc ? ta.compareTo(tb) : tb.compareTo(ta);
          });
        case BookmarkSort.sourceAsc:
          final lowerTitles = <String, String>{
            for (final item in filtered) item.id: item.title.toLowerCase(),
          };
          final lowerSubs = <String, String>{
            for (final item in filtered) item.id: item.subtitle.toLowerCase(),
          };
          filtered.sort((a, b) {
            final subCmp = lowerSubs[a.id]!.compareTo(lowerSubs[b.id]!);
            return subCmp != 0
                ? subCmp
                : lowerTitles[a.id]!.compareTo(lowerTitles[b.id]!);
          });
      }
    }

    final result = List<BookmarkItem>.unmodifiable(filtered);
    _visibleItemsCache[section] = _VisibleItemsCacheEntry(
      workingRevision: _workingRevision,
      selectedCollectionId: selectedCol,
      query: query,
      sortMode: sort,
      items: result,
    );
    return result;
  }

  WorkspaceStats statsFor(BookmarkSection section) {
    final selectedCol = _selectedCollectionIds[section];
    final query = (_searchQueries[section] ?? '').trim().toLowerCase();
    final sort = sortMode(section);

    final cached = _statsCache[section];
    if (cached != null &&
        cached.workingRevision == _workingRevision &&
        cached.selectedCollectionId == selectedCol &&
        cached.query == query &&
        cached.sortMode == sort) {
      return cached.stats;
    }

    final excludeLiked = _shouldExcludeLiked(section, selectedCol);
    final likedIds = excludeLiked
        ? _likedYouTubeCollectionIds()
        : const <String>{};
    final allCols = collectionsFor(section);
    final allItems = allItemsForSection(section);
    final sectionCollectionCount = excludeLiked && likedIds.isNotEmpty
        ? allCols.where((c) => !likedIds.contains(c.id)).length
        : allCols.length;
    final sectionItems = excludeLiked && likedIds.isNotEmpty
        ? allItems
              .where((i) => !likedIds.contains(i.collectionId))
              .toList(growable: false)
        : allItems;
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

    final stats = WorkspaceStats(
      collectionCount: sectionCollectionCount,
      totalItemCount: sectionItems.length,
      visibleItemCount: visible.length,
      oldestDate: oldest,
      newestDate: newest,
    );
    _statsCache[section] = _StatsCacheEntry(
      workingRevision: _workingRevision,
      selectedCollectionId: selectedCol,
      query: query,
      sortMode: sort,
      stats: stats,
    );
    return stats;
  }

  bool canReorderItems(BookmarkSection section) {
    if (section == BookmarkSection.youtube && isVirtualWatchLaterSelected) {
      return false;
    }
    return _selectedCollectionIds[section] != null &&
        sortMode(section) == BookmarkSort.manual &&
        (_searchQueries[section] ?? '').trim().isEmpty;
  }

  bool _revealAncestors(String? collectionId) {
    var revealed = false;
    if (collectionId != null) {
      final byId = _index.collectionById;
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
    if (revealed) _collapsedRevision++;
    return revealed;
  }

  void selectCollection(BookmarkSection section, String? collectionId) {
    final revealed = _revealAncestors(collectionId);
    if (_selectedCollectionIds[section] == collectionId &&
        !revealed &&
        _highlightedCollectionId == null &&
        _highlightedItemId == null) {
      return;
    }
    _selectedCollectionIds[section] = collectionId;
    _selectedItemIds.clear();
    _highlightedCollectionId = null;
    _highlightedItemId = null;
    notifyListeners();
  }

  void focusFromGraph({
    required BookmarkSection section,
    String? collectionId,
    String? itemId,
  }) {
    _revealAncestors(collectionId);
    _selectedCollectionIds[section] = collectionId;
    _searchQueries[section] = '';
    _highlightedCollectionId = collectionId;
    _highlightedItemId = itemId;
    _selectedItemIds.clear();
    if (itemId != null && _draft.items.any((i) => i.id == itemId)) {
      _selectedItemIds.add(itemId);
    }
    _pendingFocusRequest = WorkspaceFocusRequest(
      id: ++_focusRequestCounter,
      section: section,
      collectionId: collectionId,
      itemId: itemId,
    );
    notifyListeners();
  }

  void setSortMode(BookmarkSection section, BookmarkSort mode) {
    if (_sortModes[section] == mode) return;
    _sortModes[section] = mode;
    notifyListeners();
  }

  void setCollectionSortMode(BookmarkSection section, CollectionSort mode) {
    if (_collectionSortModes[section] == mode) return;
    _collectionSortModes[section] = mode;
    notifyListeners();
  }

  void applyCurrentCollectionSortAsManualOrder(BookmarkSection section) {
    final mode = collectionSortMode(section);
    _collections.applyOrder(_sortedCollectionsForMode(section, mode));
    _collectionSortModes[section] = CollectionSort.manual;
    _markWorkingChanged();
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
    if (_selectedItemIds.isEmpty && _highlightedItemId == null) return;
    _selectedItemIds.clear();
    _highlightedItemId = null;
    notifyListeners();
  }

  // --- Working-copy mutations (staged until Save & Sync or Cancel) ---

  BookmarkCollection createCollection({
    required BookmarkSection section,
    required String title,
    String description = '',
    String? parentId,
  }) {
    final created = _collections.createCollection(
      section: section,
      title: title,
      description: description,
      parentId: parentId,
    );
    if (created.parentId != null) {
      _collapsedCollectionIds.remove(created.parentId);
    }
    _selectedCollectionIds[section] = created.id;
    _markWorkingChanged();
    notifyListeners();
    return created;
  }

  List<BookmarkCollection> validParentsFor(BookmarkCollection collection) =>
      _collections.validParentsFor(collection);

  void updateCollection({
    required String collectionId,
    required String title,
    String? description,
    String? parentId,
    bool updateParentId = false,
  }) {
    _collections.updateCollection(
      collectionId: collectionId,
      title: title,
      description: description,
      parentId: parentId,
      updateParentId: updateParentId,
    );
    _markWorkingChanged();
    notifyListeners();
  }

  void deleteCollection(String collectionId) {
    final removed = _collections.deleteCollection(collectionId);
    if (removed.isEmpty) return;
    _collapsedCollectionIds.removeAll(removed);
    _selectedItemIds.retainAll(_draft.items.map((i) => i.id));
    _selectedCollectionIds.updateAll(
      (_, id) => removed.contains(id) ? null : id,
    );
    _markWorkingChanged();
    notifyListeners();
  }

  void reorderCollections(BookmarkSection section, int oldIndex, int newIndex) {
    if (collectionSortMode(section) != CollectionSort.manual) return;
    _collections.reorderCollections(
      section,
      regularVisibleCollectionsFor(section),
      oldIndex,
      newIndex,
    );
    _markWorkingChanged();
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

    final nextOrder = _draft.nextItemOrder(collectionId);

    final item = BookmarkItem(
      id: 'item_${section.name}_${now.microsecondsSinceEpoch}_${_draft.nextLocalId()}',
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

    _draft.items = <BookmarkItem>[..._draft.items, item];
    _markWorkingChanged();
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
    String? previousCollection;
    _draft.items = _draft.items.map((item) {
      if (item.id != itemId) return item;
      final moved = item.collectionId != collectionId;
      if (moved) previousCollection = item.collectionId;
      final newOrder = moved ? _draft.nextItemOrder(collectionId) : item.order;
      final videoId = item.section == BookmarkSection.youtube
          ? UrlUtils.extractYouTubeVideoId(normalizedUrl)
          : null;
      final changedVideo =
          videoId != null &&
          videoId != UrlUtils.extractYouTubeVideoId(item.url);
      var thumbnail = thumbnailUrl ?? item.thumbnailUrl;
      if (videoId != null &&
          (thumbnail == null ||
              (changedVideo && thumbnail == item.thumbnailUrl))) {
        thumbnail = UrlUtils.youtubeThumbnailUrl(videoId);
      }
      return item.copyWith(
        collectionId: collectionId,
        title: title.trim(),
        url: normalizedUrl,
        subtitle: subtitle?.trim() ?? item.subtitle,
        thumbnailUrl: thumbnail,
        clearPublishedAt: changedVideo,
        clearDurationSeconds: changedVideo,
        notes: notes?.trim() ?? item.notes,
        tags: tags ?? item.tags,
        addedAt: (addedAt ?? item.addedAt).toUtc(),
        updatedAt: now,
        order: newOrder,
      );
    }).toList();
    if (previousCollection != null) {
      _draft.normalizeItemOrders(previousCollection!);
    }
    _markWorkingChanged();
    notifyListeners();
  }

  void deleteItems(Iterable<String> ids) {
    final idSet = ids.toSet();
    if (idSet.isEmpty) return;

    final affectedCols = _draft.items
        .where((i) => idSet.contains(i.id))
        .map((i) => i.collectionId)
        .toSet();
    _draft.items = _draft.items.where((i) => !idSet.contains(i.id)).toList();
    _selectedItemIds.removeAll(idSet);
    for (final colId in affectedCols) {
      _draft.normalizeItemOrders(colId);
    }
    _markWorkingChanged();
    notifyListeners();
  }

  void reorderItems(BookmarkSection section, int oldIndex, int newIndex) {
    if (!canReorderItems(section)) return;

    final list = List<BookmarkItem>.from(visibleItems(section));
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
    _applyItemOrder(section, orderMap);
  }

  void applyCurrentSortAsManualOrder(BookmarkSection section) {
    if (searchQuery(section).trim().isNotEmpty) return;
    final nextOrder = <String, int>{};
    final orderByItemId = <String, int>{};
    for (final item in visibleItems(section)) {
      final order = nextOrder[item.collectionId] ?? 0;
      orderByItemId[item.id] = order;
      nextOrder[item.collectionId] = order + 1;
    }
    _applyItemOrder(section, orderByItemId);
  }

  void _applyItemOrder(
    BookmarkSection section,
    Map<String, int> orderByItemId,
  ) {
    final now = DateTime.now().toUtc();
    _draft.items = _draft.items.map((item) {
      final order = orderByItemId[item.id];
      return order == null || order == item.order
          ? item
          : item.copyWith(order: order, updatedAt: now);
    }).toList();
    _sortModes[section] = BookmarkSort.manual;
    _markWorkingChanged();
    notifyListeners();
  }

  void moveItems(Iterable<String> itemIds, String targetCollectionId) {
    final idSet = itemIds.toSet();
    if (idSet.isEmpty) return;

    final targetCol = _draft.collections
        .where((c) => c.id == targetCollectionId)
        .firstOrNull;
    if (targetCol == null) return;

    final now = DateTime.now().toUtc();
    var nextOrder = _draft.nextItemOrder(targetCollectionId);
    final sourceCols = <String>{};

    _draft.items = _draft.items.map((item) {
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
      _draft.normalizeItemOrders(colId);
    }
    _selectedItemIds.removeAll(idSet);
    _markWorkingChanged();
    notifyListeners();
  }

  CleanupAnalysis analyzeCleanup(BookmarkSection section) {
    final selectedCol = _selectedCollectionIds[section];
    final cached = _cleanupCache[section];
    if (cached != null &&
        cached.workingRevision == _workingRevision &&
        cached.selectedCollectionId == selectedCol) {
      return cached.analysis;
    }
    final analysis = _cleanupService.analyze(
      section: section,
      collections: _draft.collections,
      items: _draft.items,
      selectedCollectionId: selectedCol,
      excludedCollectionIds: _shouldExcludeLiked(section, selectedCol)
          ? _likedYouTubeCollectionIds()
          : const <String>{},
    );
    _cleanupCache[section] = _CleanupCacheEntry(
      workingRevision: _workingRevision,
      selectedCollectionId: selectedCol,
      analysis: analysis,
    );
    return analysis;
  }

  void selectItemsByIds(Iterable<String> itemIds) {
    final existing = _draft.items.map((i) => i.id).toSet();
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
        _draft.collections = _draft.collections
            .where((c) => !removeIds.contains(c.id))
            .toList();
        _collapsedCollectionIds.removeAll(removeIds);
        if (removeIds.contains(_selectedCollectionIds[section])) {
          _selectedCollectionIds[section] = null;
        }
        _collections.normalizeOrders(section);
        _markWorkingChanged();
        notifyListeners();
        return removeIds.length;

      case CleanupActionId.mergeDuplicateCollections:
        if (analysis.duplicateCollectionGroups.isEmpty) return 0;
        final dupToKeep = _collections.mergeDuplicates(
          section,
          analysis.duplicateCollectionGroups,
        );
        _selectedItemIds.retainAll(_draft.items.map((i) => i.id));
        _collapsedCollectionIds.removeAll(dupToKeep.keys);
        final selected = _selectedCollectionIds[section];
        if (selected != null && dupToKeep.containsKey(selected)) {
          _selectedCollectionIds[section] = dupToKeep[selected];
        }
        _markWorkingChanged();
        notifyListeners();
        return dupToKeep.length;

      case CleanupActionId.cleanTrackingUrls:
        if (analysis.cleanableUrls.isEmpty) return 0;
        _draft.items = _draft.items.map((item) {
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
        _markWorkingChanged();
        notifyListeners();
        return analysis.cleanableUrls.length;

      case CleanupActionId.upgradeHttpToHttps:
        if (analysis.upgradableHttpUrls.isEmpty) return 0;
        _draft.items = _draft.items.map((item) {
          final upgraded = analysis.upgradableHttpUrls[item.id];
          if (upgraded == null) return item;
          return item.copyWith(url: upgraded, updatedAt: now);
        }).toList();
        _markWorkingChanged();
        notifyListeners();
        return analysis.upgradableHttpUrls.length;

      case CleanupActionId.sortBySourceAndLock:
        final orderMap = analysis.orderByItemId;
        if (orderMap.isEmpty) return 0;
        _applyItemOrder(section, orderMap);
        return orderMap.length;
    }
  }

  int mergeCollections({
    required BookmarkSection section,
    required List<String> sourceCollectionIds,
    required String targetCollectionId,
    bool deleteSources = true,
  }) {
    final merged = _collections.mergeCollections(
      section: section,
      sourceCollectionIds: sourceCollectionIds,
      targetCollectionId: targetCollectionId,
      deleteSources: deleteSources,
    );
    if (merged == 0) return 0;
    _collapsedCollectionIds.retainAll(_index.collectionById.keys);
    _selectedItemIds.clear();
    _markWorkingChanged();
    selectCollection(section, targetCollectionId);
    notifyListeners();
    return merged;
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
    final newCols = _collections.mergeImported(
      section: section,
      collections: collections,
      items: items,
      replaceSection: replaceSection,
    );
    if (replaceSection) _selectedCollectionIds[section] = null;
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
    _markWorkingChanged();
    notifyListeners();
  }

  Future<({int collections, int items})> importChromeProfileFile(
    ChromeProfileFile profile,
  ) async {
    final raw = await _chromeReader.readProfileFile(profile.path);
    final parsed = _chromeParser.parseChromeJson(raw);
    _draft.pendingChromeProfile = (profile: profile, raw: raw);
    mergeImported(
      section: BookmarkSection.chrome,
      collections: parsed.collections,
      items: parsed.items,
      replaceSection: true,
    );
    return (collections: parsed.collections.length, items: parsed.items.length);
  }

  // --- Save & Sync / Cancel ---

  void cancelChanges([BookmarkSection? section]) {
    if (_isSyncing) return;
    _draft.cancel(section);
    _selectedItemIds.retainAll(
      _draft.items
          .where((i) => section != null && i.section != section)
          .map((i) => i.id),
    );
    for (final sec in BookmarkSection.values) {
      if (section == null || sec == section) _checkSelection(sec);
    }
    _syncErrors.removeWhere((key, _) => section == null || key == section);
    _markWorkingChanged();
    notifyListeners();
  }

  void _checkSelection(BookmarkSection section) {
    final selected = _selectedCollectionIds[section];
    if (selected != virtualWatchLaterId &&
        !_index.collectionById.containsKey(selected)) {
      _selectedCollectionIds[section] = null;
    }
    if (_selectedItemIds.isNotEmpty) {
      _selectedItemIds.retainAll(_draft.items.map((i) => i.id));
    }
  }

  Future<void> saveAndSync(
    BookmarkSection section, {
    required AuthUser user,
  }) async {
    if (!hasPendingChangesFor(section)) return;
    await _runSync(section, () => _sync.save(section, user));
  }

  Future<void> reloadFromSource({
    required AuthUser user,
    required BookmarkSection section,
  }) => _runSync(section, () => _sync.reload(section, user));

  Future<void> _runSync(
    BookmarkSection section,
    Future<void> Function() run,
  ) async {
    if (_isSyncing) throw StateError('Workspace sync already in progress.');
    final generation = _workspaceGeneration;
    _isSyncing = true;
    final before = _draft.committedItems;
    _syncErrors.remove(section);
    notifyListeners();
    try {
      if (generation == _workspaceGeneration) await run();
    } catch (e) {
      if (generation == _workspaceGeneration) {
        final message = e is FormatException ? e.message : e.toString();
        _syncErrors[section] =
            section == BookmarkSection.youtube &&
                !identical(before, _draft.committedItems)
            ? '${S.current.youtubePartialSync} $message'
            : message;
      }
      rethrow;
    } finally {
      if (generation == _workspaceGeneration) {
        _isSyncing = false;
        _markWorkingChanged();
        _checkSelection(section);
        notifyListeners();
      }
    }
  }

  WorkspaceReconcileResult reconcileFreshSnapshot(
    CapabilityProbeResult fresh, {
    bool forceOverwritePending = false,
  }) {
    var totalCollectionChanges = 0;
    var totalItemChanges = 0;
    var hasDeferredConflict = false;
    var mutated = false;

    for (final section in BookmarkSection.values) {
      final diff = _draft.compare(section, fresh.collections, fresh.items);
      final colChanges =
          diff.addedCollections.length +
          diff.updatedCollections.length +
          diff.deletedCollections.length +
          diff.reorderedCollectionIds.length;
      final itemChanges =
          diff.addedItems.length +
          diff.updatedItems.length +
          diff.movedItems.length +
          diff.reorderedItems.length +
          diff.deletedItems.length;
      totalCollectionChanges += colChanges;
      totalItemChanges += itemChanges;

      if (section == BookmarkSection.chrome &&
          diff.isEmpty &&
          fresh.originalChromeJson != null) {
        _draft.originalChromeJson = fresh.originalChromeJson;
      }
      if (diff.isEmpty) continue;
      if (_isSyncing ||
          (hasPendingChangesFor(section) && !forceOverwritePending)) {
        hasDeferredConflict = true;
        continue;
      }

      if (section == BookmarkSection.chrome) {
        _draft.originalChromeJson = fresh.originalChromeJson;
      }
      _syncErrors.remove(section);
      _draft.replace(section, (
        collections: fresh.collections
            .where((c) => c.section == section)
            .toList(),
        items: fresh.items.where((i) => i.section == section).toList(),
      ));
      if (section == BookmarkSection.youtube) _sync.reset();
      _markWorkingChanged();
      _checkSelection(section);
      mutated = true;
    }

    if (mutated) notifyListeners();

    return WorkspaceReconcileResult(
      hasChanges: totalCollectionChanges > 0 || totalItemChanges > 0,
      collectionsChanged: totalCollectionChanges,
      itemsChanged: totalItemChanges,
      hasDeferredConflict: hasDeferredConflict,
    );
  }
}
