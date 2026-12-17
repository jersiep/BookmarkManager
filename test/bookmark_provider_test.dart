import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/models/bookmark_sort.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:bookmark_manager/services/chrome_local_reader.dart';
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
    provider.reorderItems(BookmarkSection.youtube, 0, 1);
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
}
