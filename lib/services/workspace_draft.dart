import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/workspace_diff.dart';
import 'chrome_local_reader.dart';
import 'workspace_diff_service.dart';
import 'workspace_index.dart';

typedef SectionSnapshot = ({
  List<BookmarkCollection> collections,
  List<BookmarkItem> items,
});

class WorkspaceDraft {
  WorkspaceDraft(this._diffService);

  final WorkspaceDiffService _diffService;
  final _diffs = <BookmarkSection, WorkspaceDiff>{};
  List<BookmarkCollection> _committedCollections = const [];
  List<BookmarkItem> _committedItems = const [];
  List<BookmarkCollection> _collections = const [];
  List<BookmarkItem> _items = const [];
  WorkspaceIndex? _index;
  int _localIdCounter = 0;

  int nextLocalId() => ++_localIdCounter;

  String? originalChromeJson;
  ({ChromeProfileFile profile, String raw})? pendingChromeProfile;

  WorkspaceIndex get index =>
      _index ??= WorkspaceIndex.build(collections, items);
  List<BookmarkCollection> get committedCollections => _committedCollections;
  List<BookmarkItem> get committedItems => _committedItems;
  List<BookmarkCollection> get collections => _collections;
  List<BookmarkItem> get items => _items;

  set collections(List<BookmarkCollection> value) {
    _collections = List.unmodifiable(value);
    _index = null;
    _diffs.clear();
  }

  set items(List<BookmarkItem> value) {
    _items = List.unmodifiable(value);
    _index = null;
    _diffs.clear();
  }

  void reset(
    List<BookmarkCollection> initialCollections,
    List<BookmarkItem> initialItems,
    String? chromeJson,
  ) {
    collections = initialCollections;
    items = initialItems;
    _committedCollections = collections;
    _committedItems = items;
    originalChromeJson = chromeJson;
    pendingChromeProfile = null;
  }

  WorkspaceDiff diffFor(BookmarkSection section) =>
      _diffs[section] ??= compare(section, collections, items);

  WorkspaceDiff compare(
    BookmarkSection section,
    List<BookmarkCollection> targetCollections,
    List<BookmarkItem> targetItems,
  ) => _diffService.computeDiff(
    section: section,
    committedCollections: committedCollections,
    committedItems: committedItems,
    workingCollections: targetCollections,
    workingItems: targetItems,
  );

  bool hasChanges(BookmarkSection section) =>
      (section == BookmarkSection.chrome && pendingChromeProfile != null) ||
      diffFor(section).isNotEmpty;

  SectionSnapshot snapshot(BookmarkSection section, {bool committed = false}) =>
      (
        collections: (committed ? committedCollections : collections)
            .where((c) => c.section == section)
            .toList(),
        items: (committed ? committedItems : items)
            .where((i) => i.section == section)
            .toList(),
      );

  void commit(BookmarkSection section, SectionSnapshot confirmed) {
    _committedCollections = List.unmodifiable([
      ...committedCollections.where((c) => c.section != section),
      ...confirmed.collections,
    ]);
    _committedItems = List.unmodifiable([
      ...committedItems.where((i) => i.section != section),
      ...confirmed.items,
    ]);
    _diffs.remove(section);
  }

  void cancel(BookmarkSection? section) {
    if (section == null || section == BookmarkSection.chrome) {
      pendingChromeProfile = null;
    }
    collections = [
      if (section != null) ...collections.where((c) => c.section != section),
      ...committedCollections.where(
        (c) => section == null || c.section == section,
      ),
    ];
    items = [
      if (section != null) ...items.where((i) => i.section != section),
      ...committedItems.where((i) => section == null || i.section == section),
    ];
  }

  void replace(BookmarkSection section, SectionSnapshot fresh) {
    commit(section, fresh);
    cancel(section);
  }

  // Keep edits made during the request. Only copy back server-assigned IDs.
  void confirmYouTube(
    SectionSnapshot confirmed,
    Map<String, String> playlistIds,
    Map<String, String> itemIds,
  ) {
    commit(BookmarkSection.youtube, confirmed);
    if (playlistIds.isNotEmpty) {
      collections = [
        for (final col in collections)
          if (col.section == BookmarkSection.youtube &&
              playlistIds.containsKey(col.id))
            col.copyWith(externalId: playlistIds[col.id])
          else
            col,
      ];
    }
    if (itemIds.isNotEmpty) {
      items = [
        for (final item in items)
          if (item.section == BookmarkSection.youtube &&
              itemIds.containsKey(item.id))
            item.copyWith(externalId: itemIds[item.id])
          else
            item,
      ];
    }
  }

  int nextItemOrder(String collectionId) {
    final existing = items.where((i) => i.collectionId == collectionId);
    if (existing.isEmpty) return 0;
    return existing.map((i) => i.order).reduce((a, b) => a > b ? a : b) + 1;
  }

  void normalizeItemOrders(String collectionId) {
    final ordered = items.where((i) => i.collectionId == collectionId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final orderMap = <String, int>{
      for (var i = 0; i < ordered.length; i++) ordered[i].id: i,
    };
    items = items.map((i) {
      final order = orderMap[i.id];
      return order == null ? i : i.copyWith(order: order);
    }).toList();
  }
}
