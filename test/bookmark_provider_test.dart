import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/models/bookmark_sort.dart';
import 'package:bookmark_manager/models/collection_sort.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:bookmark_manager/services/account_capability_service.dart';
import 'package:bookmark_manager/services/chrome_local_reader.dart';
import 'package:bookmark_manager/services/chrome_bookmark_parser.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeYouTubeApi extends YouTubeApi {
  final List<String> calls = <String>[];

  @override
  Future<String> createPlaylist({
    required String title,
    String description = '',
  }) async {
    calls.add('createPlaylist:$title');
    return 'remote_pl_new';
  }

  @override
  Future<void> updatePlaylist({
    required String playlistId,
    required String title,
    String description = '',
  }) async {
    calls.add('updatePlaylist:$playlistId:$title');
  }

  @override
  Future<void> deletePlaylist(String playlistId) async {
    calls.add('deletePlaylist:$playlistId');
  }

  @override
  Future<String> addVideoToPlaylist({
    required String playlistId,
    required String videoId,
    int? position,
  }) async {
    calls.add('addVideo:$playlistId:$videoId:$position');
    return 'remote_item_new';
  }

  @override
  Future<void> updatePlaylistItemPosition({
    required String playlistItemId,
    required String playlistId,
    required String videoId,
    required int position,
  }) async {
    calls.add('reorderItem:$playlistItemId:$position');
  }

  @override
  Future<void> deletePlaylistItem(String playlistItemId) async {
    calls.add('deleteItem:$playlistItemId');
  }
}

class _FakeChromeReader extends ChromeLocalReader {
  String? writtenPath;
  String? writtenJson;
  String? source;
  @override
  Future<String> readProfileFile(String path) async =>
      source ??
      '{"roots":{"bookmark_bar":{"id":"1","name":"$path","children":[]}}}';

  @override
  Future<void> writeProfileFileWithBackup(
    String path,
    String updatedJson,
  ) async {
    writtenPath = path;
    writtenJson = updatedJson;
  }
}

void main() {
  late _FakeYouTubeApi ytApi;
  late _FakeChromeReader chromeReader;
  late BookmarkProvider provider;

  final baseDate = DateTime.utc(2026, 6, 1);

  setUp(() {
    ytApi = _FakeYouTubeApi();
    chromeReader = _FakeChromeReader();
    provider = BookmarkProvider(youtubeApi: ytApi, chromeReader: chromeReader);

    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_1',
          section: BookmarkSection.youtube,
          title: 'Playlist One',
          externalId: 'PL_1',
          order: 0,
          createdAt: baseDate,
          updatedAt: baseDate,
        ),
        BookmarkCollection(
          id: 'yt_2',
          section: BookmarkSection.youtube,
          title: 'Playlist Two',
          externalId: 'PL_2',
          order: 1,
          createdAt: baseDate,
          updatedAt: baseDate,
        ),
        BookmarkCollection(
          id: 'chr_1',
          section: BookmarkSection.chrome,
          title: 'Bookmarks Bar',
          externalId: '1',
          order: 0,
          createdAt: baseDate,
          updatedAt: baseDate,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'v1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Beta Video',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
          subtitle: 'Channel B',
          order: 0,
          addedAt: DateTime.utc(2026, 5, 1),
          updatedAt: DateTime.utc(2026, 5, 1),
          externalId: 'PI_1',
        ),
        BookmarkItem(
          id: 'v2',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Alpha Video',
          url: 'https://www.youtube.com/watch?v=984RYn8d4_M',
          subtitle: 'Channel A',
          order: 1,
          addedAt: DateTime.utc(2026, 7, 1),
          updatedAt: DateTime.utc(2026, 7, 1),
          externalId: 'PI_2',
        ),
        BookmarkItem(
          id: 'b1',
          section: BookmarkSection.chrome,
          collectionId: 'chr_1',
          title: 'Flutter Dev',
          url: 'https://flutter.dev/',
          subtitle: 'flutter.dev',
          order: 0,
          addedAt: DateTime.utc(2026, 4, 1),
          updatedAt: DateTime.utc(2026, 4, 1),
          externalId: '10',
        ),
      ],
    );
  });

  test('sorts, filters, calculates stats, and locks sort as manual', () {
    provider.selectCollection(BookmarkSection.youtube, 'yt_1');
    provider.setSortMode(BookmarkSection.youtube, BookmarkSort.titleAsc);
    var visible = provider.visibleItems(BookmarkSection.youtube);
    expect(visible.map((e) => e.id).toList(), <String>['v2', 'v1']);

    provider.applyCurrentSortAsManualOrder(BookmarkSection.youtube);
    expect(provider.sortMode(BookmarkSection.youtube), BookmarkSort.manual);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isTrue);

    provider.setSearchQuery(BookmarkSection.youtube, 'Alpha');
    visible = provider.visibleItems(BookmarkSection.youtube);
    expect(visible.length, 1);

    final stats = provider.statsFor(BookmarkSection.youtube);
    expect(stats.collectionCount, 2);
    expect(stats.totalItemCount, 2);
    expect(stats.visibleItemCount, 1);
  });

  test('search results cannot overwrite hidden manual positions', () {
    const section = BookmarkSection.youtube;
    provider.selectCollection(section, 'yt_1');
    provider.setSortMode(section, BookmarkSort.titleAsc);
    provider.setSearchQuery(section, 'Alpha');
    provider.applyCurrentSortAsManualOrder(section);
    expect(provider.hasPendingChangesFor(section), isFalse);
    expect(provider.sortMode(section), BookmarkSort.titleAsc);
  });

  test('cancelChanges reverts all mutations back to committed state', () {
    provider.createCollection(
      section: BookmarkSection.youtube,
      title: 'Temporary Playlist',
    );
    provider.moveItems(<String>['v1'], 'yt_2');
    provider.deleteItems(<String>['v2']);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isTrue);

    provider.cancelChanges(BookmarkSection.youtube);

    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isFalse);
    expect(provider.collectionsFor(BookmarkSection.youtube).length, 2);
    final restored = provider.visibleItems(BookmarkSection.youtube);
    expect(restored.length, 2);
    expect(restored.firstWhere((e) => e.id == 'v1').collectionId, 'yt_1');
  });

  test(
    'Chrome reload and batch operations leave YouTube drafts alone',
    () async {
      provider.deleteItems(['v1']);
      provider.selectItemsByIds(['v2', 'b1']);
      expect(provider.selectedItemIdsFor(BookmarkSection.chrome), {'b1'});
      await provider.reloadFromSource(
        user: const AuthUser(
          id: 'u',
          email: 'u@example.com',
          displayName: 'User',
          chromeProfilePath: 'A',
        ),
        section: BookmarkSection.chrome,
      );
      expect(provider.selectedItemIds, {'v2'});
      expect(
        provider.diffFor(BookmarkSection.youtube).deletedItems.single.id,
        'v1',
      );
    },
  );

  test(
    'cancel discards pending Chrome profile and its write destination',
    () async {
      const profile = ChromeProfileFile(
        browserName: 'Chrome',
        profileDirName: 'Default',
        label: 'B',
        path: 'B',
      );
      await provider.importChromeProfileFile(profile);
      expect(provider.pendingChromeProfile, profile);
      provider.cancelChanges(BookmarkSection.chrome);
      expect(provider.pendingChromeProfile, isNull);
      provider.addItem(
        section: BookmarkSection.chrome,
        collectionId: 'chr_1',
        title: 'New',
        url: 'https://dart.dev/',
      );
      await provider.saveAndSync(
        BookmarkSection.chrome,
        user: const AuthUser(
          id: 'u',
          email: 'u@example.com',
          displayName: 'User',
          chromeProfilePath: 'A',
        ),
      );
      expect(chromeReader.writtenPath, 'A');
      expect(chromeReader.writtenJson, contains('https://dart.dev/'));
    },
  );

  test('deep moves and merges cannot orphan a Chrome subtree', () {
    const chrome = BookmarkSection.chrome;
    final a = provider.createCollection(
      section: chrome,
      title: 'A',
      parentId: 'chr_1',
    );
    final b = provider.createCollection(
      section: chrome,
      title: 'B',
      parentId: a.id,
    );
    final c = provider.createCollection(
      section: chrome,
      title: 'C',
      parentId: b.id,
    );
    expect(provider.validParentsFor(a).map((c) => c.id), ['chr_1']);
    provider.updateCollection(
      collectionId: a.id,
      title: 'A',
      parentId: c.id,
      updateParentId: true,
    );
    expect(
      provider
          .collectionsFor(chrome)
          .singleWhere((col) => col.id == a.id)
          .parentId,
      'chr_1',
    );
    provider.mergeCollections(
      section: chrome,
      sourceCollectionIds: [a.id],
      targetCollectionId: c.id,
    );
    const parser = ChromeBookmarkParser();
    final json = parser.serializeChromeJson(
      collections: provider.workingCollections,
      items: provider.workingItems,
    );
    expect(parser.parseChromeJson(json).collections.map((c) => c.title), [
      'Bookmarks Bar',
      'C',
      'B',
    ]);
  });

  test('a save leaves edits made during I/O pending', () async {
    const user = AuthUser(
      id: 'u',
      email: 'u@example.com',
      displayName: 'User',
      chromeProfilePath: 'A',
    );
    provider.deleteItems(['b1']);
    final saving = provider.saveAndSync(BookmarkSection.chrome, user: user);
    provider.addItem(
      section: BookmarkSection.chrome,
      collectionId: 'chr_1',
      title: 'Later',
      url: 'https://example.org/',
    );
    await saving;
    expect(chromeReader.writtenJson, isNot(contains('https://example.org/')));
    expect(
      provider.diffFor(BookmarkSection.chrome).addedItems.single.title,
      'Later',
    );
    chromeReader.source = '{"roots":{}}';
    await expectLater(
      provider.saveAndSync(BookmarkSection.chrome, user: user),
      throwsFormatException,
    );
    expect(provider.hasPendingChangesFor(BookmarkSection.chrome), isTrue);
  });

  test('saveAndSync pushes YouTube diff and writes Chrome profile', () async {
    const user = AuthUser(
      id: 'u1',
      email: 'user@example.com',
      displayName: 'Real User',
      youtubeEnabled: true,
      chromeEnabled: true,
      chromeProfilePath: 'C:/FakeChrome/Default/Bookmarks',
    );

    provider.selectCollection(BookmarkSection.youtube, 'yt_1');
    provider.updateItem(
      itemId: 'v1',
      collectionId: 'yt_1',
      title: 'Beta Video',
      url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
      notes: 'Edited before reordering',
    );
    provider.reorderItems(BookmarkSection.youtube, 0, 1);
    expect(
      provider.diffFor(BookmarkSection.youtube).updatedItems.single.id,
      'v1',
    );
    provider.addItem(
      section: BookmarkSection.youtube,
      collectionId: 'yt_2',
      title: 'New Video',
      url: 'https://www.youtube.com/watch?v=K6J1A7b9Q2s',
    );

    await provider.saveAndSync(BookmarkSection.youtube, user: user);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isFalse);
    expect(ytApi.calls, contains('addVideo:PL_2:K6J1A7b9Q2s:0'));
    expect(ytApi.calls, contains('reorderItem:PI_1:1'));

    provider.addItem(
      section: BookmarkSection.chrome,
      collectionId: 'chr_1',
      title: 'Dart Docs',
      url: 'https://dart.dev/',
    );
    await provider.saveAndSync(BookmarkSection.chrome, user: user);
    expect(provider.hasPendingChangesFor(BookmarkSection.chrome), isFalse);
    expect(chromeReader.writtenPath, 'C:/FakeChrome/Default/Bookmarks');
    expect(chromeReader.writtenJson, contains('https://dart.dev/'));
  });

  test('collapses and expands nested Chrome folders and preserves subtree counts', () {
    final child = provider.createCollection(
      section: BookmarkSection.chrome,
      title: 'Subfolder',
      parentId: 'chr_1',
    );
    final grandChild = provider.createCollection(
      section: BookmarkSection.chrome,
      title: 'Deep Folder',
      parentId: child.id,
    );
    provider.addItem(
      section: BookmarkSection.chrome,
      collectionId: grandChild.id,
      title: 'Deep Link',
      url: 'https://dart.dev/guides',
    );

    expect(provider.hasChildCollections('chr_1'), isTrue);
    expect(provider.visibleCollectionsFor(BookmarkSection.chrome).length, 3);
    expect(provider.subtreeItemCountForCollection('chr_1'), 2);

    // Collapse root folder: both child and grandchild disappear from visible list
    provider.toggleCollectionCollapsed('chr_1');
    expect(provider.isCollectionCollapsed('chr_1'), isTrue);
    expect(
      provider.visibleCollectionsFor(BookmarkSection.chrome).map((c) => c.id),
      <String>['chr_1'],
    );

    // Creating a new child under collapsed parent expands parent automatically
    final extra = provider.createCollection(
      section: BookmarkSection.chrome,
      title: 'New Child',
      parentId: 'chr_1',
    );
    expect(provider.isCollectionCollapsed('chr_1'), isFalse);
    expect(
      provider
          .visibleCollectionsFor(BookmarkSection.chrome)
          .any((c) => c.id == extra.id),
      isTrue,
    );

    // Collapse all & expand all
    provider.collapseAllCollections(BookmarkSection.chrome);
    expect(provider.areAllCollapsibleCollapsed(BookmarkSection.chrome), isTrue);
    expect(provider.visibleCollectionsFor(BookmarkSection.chrome).length, 1);

    provider.expandAllCollections(BookmarkSection.chrome);
    expect(
      provider.areAllCollapsibleCollapsed(BookmarkSection.chrome),
      isFalse,
    );
    expect(provider.visibleCollectionsFor(BookmarkSection.chrome).length, 4);
  });

  test('pins Liked Videos then Watch Later, reorders regular playlists, and reveals collapsed folder on select', () {
    provider.createCollection(
      section: BookmarkSection.youtube,
      title: 'Watch Later',
    );
    provider.createCollection(
      section: BookmarkSection.youtube,
      title: 'Liked Videos',
    );

    final pinned = provider.pinnedCollectionsFor(BookmarkSection.youtube);
    expect(pinned.map((c) => c.title).toList(), <String>[
      'Liked Videos',
      'Watch Later',
    ]);

    final regular = provider.regularVisibleCollectionsFor(
      BookmarkSection.youtube,
    );
    expect(regular.map((c) => c.title).toList(), <String>[
      'Playlist One',
      'Playlist Two',
    ]);

    provider.reorderCollections(BookmarkSection.youtube, 0, 1);
    expect(
      provider
          .regularVisibleCollectionsFor(BookmarkSection.youtube)
          .map((c) => c.title)
          .toList(),
      <String>['Playlist Two', 'Playlist One'],
    );

    final child = provider.createCollection(
      section: BookmarkSection.chrome,
      title: 'Nested Child',
      parentId: 'chr_1',
    );
    provider.selectCollection(BookmarkSection.chrome, null);
    provider.collapseAllCollections(BookmarkSection.chrome);
    expect(provider.isCollectionCollapsed('chr_1'), isTrue);

    provider.selectCollection(BookmarkSection.chrome, child.id);
    expect(provider.isCollectionCollapsed('chr_1'), isFalse);
    expect(provider.selectedCollectionId(BookmarkSection.chrome), child.id);
  });

  test('reconcileFreshSnapshot applies updates, skips unchanged, and protects pending edits', () {
    const user = AuthUser(
      id: 'u1',
      email: 'user@example.com',
      displayName: 'Real User',
      youtubeEnabled: true,
      chromeEnabled: true,
    );

    final sameOutcome = provider.reconcileFreshSnapshot(
      CapabilityProbeResult(
        user: user,
        collections: provider.committedCollections,
        items: provider.committedItems,
      ),
    );
    expect(sameOutcome.hasChanges, isFalse);
    expect(sameOutcome.hasDeferredConflict, isFalse);

    // Select a playlist and search before remote update arrives.
    provider.selectCollection(BookmarkSection.youtube, 'yt_1');
    provider.setSearchQuery(BookmarkSection.youtube, 'Video');

    // Also stage a local edit in Chrome section so Chrome has pending changes.
    provider.addItem(
      section: BookmarkSection.chrome,
      collectionId: 'chr_1',
      title: 'Unsaved Chrome Draft',
      url: 'https://dart.dev/',
    );
    expect(provider.hasPendingChangesFor(BookmarkSection.chrome), isTrue);

    final now = DateTime.utc(2026, 4, 2);
    final freshYouTubeItem = BookmarkItem(
      id: 'v_new_remote',
      section: BookmarkSection.youtube,
      collectionId: 'yt_1',
      title: 'Gamma Video',
      url: 'https://www.youtube.com/watch?v=9bZkp7q19f0',
      subtitle: 'Remote Channel',
      order: 2,
      addedAt: now,
      updatedAt: now,
      externalId: 'PI_NEW',
    );
    final freshChromeItem = BookmarkItem(
      id: 'chr_remote_new',
      section: BookmarkSection.chrome,
      collectionId: 'chr_1',
      title: 'Remote Chrome Bookmark',
      url: 'https://pub.dev/',
      subtitle: 'pub.dev',
      order: 1,
      addedAt: now,
      updatedAt: now,
    );

    final freshSnapshot = CapabilityProbeResult(
      user: user,
      collections: provider.committedCollections,
      items: <BookmarkItem>[
        ...provider.committedItems,
        freshYouTubeItem,
        freshChromeItem,
      ],
    );

    final outcome = provider.reconcileFreshSnapshot(freshSnapshot);
    expect(outcome.hasChanges, isTrue);
    expect(outcome.hasDeferredConflict, isTrue);
    // YouTube had no pending edits: updated immediately while keeping selection & query.
    expect(provider.selectedCollectionId(BookmarkSection.youtube), 'yt_1');
    expect(provider.searchQuery(BookmarkSection.youtube), 'Video');
    expect(
      provider.visibleItems(BookmarkSection.youtube).any((i) => i.id == 'v_new_remote'),
      isTrue,
    );
    // Chrome had unsaved edits: preserved user draft instead of overwriting.
    expect(
      provider.allItemsForSection(BookmarkSection.chrome).any((i) => i.title == 'Unsaved Chrome Draft'),
      isTrue,
    );
    expect(
      provider.allItemsForSection(BookmarkSection.chrome).any((i) => i.id == 'chr_remote_new'),
      isFalse,
    );

    provider.deleteItems(['v1']);
    // Explicitly forcing apply overwrites pending Chrome draft cleanly.
    final applied = provider.reconcileFreshSnapshot(
      freshSnapshot,
      forceOverwritePending: true,
    );
    expect(applied.hasDeferredConflict, isFalse);
    expect(provider.diffFor(BookmarkSection.youtube).deletedItems.single.id, 'v1');
    expect(provider.hasPendingChangesFor(BookmarkSection.chrome), isFalse);
    expect(
      provider.allItemsForSection(BookmarkSection.chrome).any((i) => i.id == 'chr_remote_new'),
      isTrue,
    );
  });

  test('memoized visibleItems, statsFor, and analyzeCleanup reflect mutations accurately', () {
    final v1 = provider.visibleItems(BookmarkSection.youtube);
    final v2 = provider.visibleItems(BookmarkSection.youtube);
    expect(identical(v1, v2), isTrue);

    final s1 = provider.statsFor(BookmarkSection.youtube);
    final s2 = provider.statsFor(BookmarkSection.youtube);
    expect(s1.visibleItemCount, s2.visibleItemCount);

    final c1 = provider.analyzeCleanup(BookmarkSection.youtube);
    final c2 = provider.analyzeCleanup(BookmarkSection.youtube);
    expect(identical(c1, c2), isTrue);

    provider.addItem(
      section: BookmarkSection.youtube,
      collectionId: 'yt_1',
      title: 'Deleted video',
      url: 'https://www.youtube.com/watch?v=9bZkp7q19f0',
    );
    final v3 = provider.visibleItems(BookmarkSection.youtube);
    final c3 = provider.analyzeCleanup(BookmarkSection.youtube);
    expect(identical(v1, v3), isFalse);
    expect(v3.length, 3);
    expect(c3.unavailableVideoIds.length, 1);
    expect(provider.statsFor(BookmarkSection.youtube).visibleItemCount, 3);
  });

  test('sorts YouTube playlists and nested Chrome folders across all CollectionSort modes and locks manual order', () {
    final now = DateTime.utc(2026, 5, 1);
    final cols = <BookmarkCollection>[
      BookmarkCollection(
        id: 'yt_b',
        section: BookmarkSection.youtube,
        title: 'Beta List',
        order: 0,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'yt_a',
        section: BookmarkSection.youtube,
        title: 'Alpha List',
        order: 1,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'yt_empty',
        section: BookmarkSection.youtube,
        title: 'Zeta Empty',
        order: 2,
        createdAt: now,
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'chr_root_b',
        section: BookmarkSection.chrome,
        title: 'Work',
        order: 0,
        createdAt: now,
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'chr_child_2',
        section: BookmarkSection.chrome,
        parentId: 'chr_root_b',
        title: 'Zebra Docs',
        order: 0,
        createdAt: now,
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'chr_child_1',
        section: BookmarkSection.chrome,
        parentId: 'chr_root_b',
        title: 'API Docs',
        order: 1,
        createdAt: now,
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'chr_root_a',
        section: BookmarkSection.chrome,
        title: 'Personal',
        order: 1,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final items = <BookmarkItem>[
      BookmarkItem(
        id: 'i1',
        section: BookmarkSection.youtube,
        collectionId: 'yt_b',
        title: 'Older Added Newer Upload',
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        order: 0,
        addedAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
        publishedAt: now.subtract(const Duration(hours: 2)),
      ),
      BookmarkItem(
        id: 'i2',
        section: BookmarkSection.youtube,
        collectionId: 'yt_a',
        title: 'Newer Added Older Upload 1',
        url: 'https://www.youtube.com/watch?v=oHg5SJYRHA0',
        order: 0,
        addedAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
        publishedAt: now.subtract(const Duration(days: 20)),
      ),
      BookmarkItem(
        id: 'i3',
        section: BookmarkSection.youtube,
        collectionId: 'yt_a',
        title: 'Newer Added Older Upload 2',
        url: 'https://www.youtube.com/watch?v=9bZkp7q19f0',
        order: 1,
        addedAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
        publishedAt: now.subtract(const Duration(days: 15)),
      ),
    ];

    provider.loadInitialSnapshot(collections: cols, items: items);

    List<String> ytIds() => provider
        .regularVisibleCollectionsFor(BookmarkSection.youtube)
        .map((c) => c.id)
        .toList();

    expect(ytIds(), <String>['yt_b', 'yt_a', 'yt_empty']);

    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.titleAsc,
    );
    expect(ytIds(), <String>['yt_a', 'yt_b', 'yt_empty']);
    expect(provider.canReorderCollections(BookmarkSection.youtube), isFalse);

    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.titleDesc,
    );
    expect(ytIds(), <String>['yt_empty', 'yt_b', 'yt_a']);

    // Latest added item: yt_a (day -1) -> yt_b (day -5) -> yt_empty (no items, always last)
    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.latestItemDesc,
    );
    expect(ytIds(), <String>['yt_a', 'yt_b', 'yt_empty']);

    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.latestItemAsc,
    );
    expect(ytIds(), <String>['yt_b', 'yt_a', 'yt_empty']);

    // Latest published YouTube video: yt_b (-2h) -> yt_a (-15d) -> yt_empty
    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.latestPublishedDesc,
    );
    expect(ytIds(), <String>['yt_b', 'yt_a', 'yt_empty']);

    // Item counts: yt_a (2) -> yt_b (1) -> yt_empty (0)
    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.itemCountDesc,
    );
    expect(ytIds(), <String>['yt_a', 'yt_b', 'yt_empty']);

    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.itemCountAsc,
    );
    expect(ytIds(), <String>['yt_empty', 'yt_b', 'yt_a']);

    // Creation date: yt_empty (0d) -> yt_a (-2d) -> yt_b (-10d)
    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.createdDesc,
    );
    expect(ytIds(), <String>['yt_empty', 'yt_a', 'yt_b']);

    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.createdAsc,
    );
    expect(ytIds(), <String>['yt_b', 'yt_a', 'yt_empty']);

    // Chrome hierarchical sibling sorting: Personal before Work, API Docs before Zebra Docs under Work.
    provider.setCollectionSortMode(
      BookmarkSection.chrome,
      CollectionSort.titleAsc,
    );
    expect(
      provider
          .regularVisibleCollectionsFor(BookmarkSection.chrome)
          .map((c) => c.id)
          .toList(),
      <String>['chr_root_a', 'chr_root_b', 'chr_child_1', 'chr_child_2'],
    );

    // Lock sorted YouTube order as manual & verify Cancel rollback.
    provider.setCollectionSortMode(
      BookmarkSection.youtube,
      CollectionSort.itemCountDesc,
    );
    provider.applyCurrentCollectionSortAsManualOrder(BookmarkSection.youtube);
    expect(
      provider.collectionSortMode(BookmarkSection.youtube),
      CollectionSort.manual,
    );
    expect(ytIds(), <String>['yt_a', 'yt_b', 'yt_empty']);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isTrue);

    provider.cancelChanges(BookmarkSection.youtube);
    expect(ytIds(), <String>['yt_b', 'yt_a', 'yt_empty']);
  });

  test('focusFromGraph expands ancestors, clears search, highlights collection and item, and emits focus request', () {
    final child = provider.createCollection(
      section: BookmarkSection.chrome,
      title: 'Deep Target',
      parentId: 'chr_1',
    );
    final targetItem = provider.addItem(
      section: BookmarkSection.chrome,
      collectionId: child.id,
      title: 'Target Entry',
      url: 'https://flutter.dev/',
    );
    provider.selectCollection(BookmarkSection.chrome, null);
    provider.collapseAllCollections(BookmarkSection.chrome);
    provider.setSearchQuery(BookmarkSection.chrome, 'nonexistent_filter');

    provider.focusFromGraph(
      section: BookmarkSection.chrome,
      collectionId: child.id,
      itemId: targetItem.id,
    );

    expect(provider.isCollectionCollapsed('chr_1'), isFalse);
    expect(provider.selectedCollectionId(BookmarkSection.chrome), child.id);
    expect(provider.searchQuery(BookmarkSection.chrome), isEmpty);
    expect(provider.highlightedCollectionId, child.id);
    expect(provider.highlightedItemId, targetItem.id);
    expect(provider.selectedItemIds, contains(targetItem.id));
    expect(provider.pendingFocusRequest?.collectionId, child.id);
    expect(provider.pendingFocusRequest?.itemId, targetItem.id);

    provider.selectCollection(BookmarkSection.chrome, 'chr_1');
    expect(provider.highlightedCollectionId, isNull);
    expect(provider.highlightedItemId, isNull);
  });

  test('includeLikedInAllItems defaults to true and excludes Liked Videos from All items when disabled', () {
    final now = DateTime.utc(2026, 6, 1);
    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_ll',
          section: BookmarkSection.youtube,
          title: 'Liked Videos',
          externalId: 'LL',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_pl',
          section: BookmarkSection.youtube,
          title: 'Tech Queue',
          externalId: 'PL_1',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'v_liked_1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_ll',
          title: 'Liked Talk',
          url: 'https://www.youtube.com/watch?v=11111111111',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v_liked_deleted',
          section: BookmarkSection.youtube,
          collectionId: 'yt_ll',
          title: 'Deleted video',
          url: 'https://www.youtube.com/watch?v=22222222222',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v_pl_1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_pl',
          title: 'Playlist Talk',
          url: 'https://www.youtube.com/watch?v=33333333333',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    expect(provider.includeLikedInAllItems, isTrue);
    expect(provider.hasLikedCollection, isTrue);
    expect(provider.allItemsCountForSection(BookmarkSection.youtube), 3);
    expect(provider.visibleItems(BookmarkSection.youtube).length, 3);
    expect(provider.statsFor(BookmarkSection.youtube).totalItemCount, 3);
    expect(
      provider.analyzeCleanup(BookmarkSection.youtube).unavailableVideoIds,
      <String>['v_liked_deleted'],
    );

    // Exclude Liked Videos from All items.
    provider.setIncludeLikedInAllItems(false);
    expect(provider.includeLikedInAllItems, isFalse);
    expect(provider.allItemsCountForSection(BookmarkSection.youtube), 1);
    expect(
      provider.visibleItems(BookmarkSection.youtube).map((i) => i.id).toList(),
      <String>['v_pl_1'],
    );
    expect(provider.statsFor(BookmarkSection.youtube).totalItemCount, 1);
    expect(provider.statsFor(BookmarkSection.youtube).collectionCount, 1);
    expect(
      provider.analyzeCleanup(BookmarkSection.youtube).unavailableVideoIds,
      isEmpty,
    );

    // Selecting Liked Videos directly still displays all Liked Videos.
    provider.selectCollection(BookmarkSection.youtube, 'yt_ll');
    expect(provider.visibleItems(BookmarkSection.youtube).length, 2);

    // Switching back to All items and re-enabling includes Liked Videos again.
    provider.selectCollection(BookmarkSection.youtube, null);
    provider.setIncludeLikedInAllItems(true);
    expect(provider.allItemsCountForSection(BookmarkSection.youtube), 3);
    expect(provider.visibleItems(BookmarkSection.youtube).length, 3);
  });
}
