import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/models/bookmark_sort.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:bookmark_manager/services/workspace_cleanup_service.dart';
import 'package:bookmark_manager/utils/url_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 6, 1, 12);

  test('YouTube cleanup detects unavailable videos, per-playlist duplicates, empty/duplicate playlists, tracking URLs, and channel grouping', () {
    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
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
          id: 'yt_1',
          section: BookmarkSection.youtube,
          title: 'Tech Talks',
          externalId: 'PL_1',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_1_dup',
          section: BookmarkSection.youtube,
          title: '  tech talks ',
          externalId: 'PL_1_DUP',
          order: 2,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_empty',
          section: BookmarkSection.youtube,
          title: 'Empty List',
          externalId: 'PL_EMPTY',
          order: 3,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'v1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Video A',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s&si=abc123&t=40s',
          subtitle: 'Zeta Channel',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v1_dup',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Video A Duplicate',
          url: 'https://youtu.be/1xipg02Wu8s',
          subtitle: 'Zeta Channel',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v2_dead',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Deleted video',
          url: 'https://www.youtube.com/watch?v=dElEtEd0001',
          subtitle: 'YouTube',
          notes: 'This video is unavailable.',
          order: 2,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v3_alpha',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Alpha Talk',
          url: 'https://www.youtube.com/watch?v=984RYn8d4_M',
          subtitle: 'Alpha Channel',
          order: 3,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v_dup_in_other',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1_dup',
          title: 'Video A in Dup Playlist',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
          subtitle: 'Zeta Channel',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v_unique_in_other',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1_dup',
          title: 'Unique Talk',
          url: 'https://www.youtube.com/watch?v=K6J1A7b9Q2s',
          subtitle: 'Beta Channel',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    var analysis = provider.analyzeCleanup(BookmarkSection.youtube);
    expect(analysis.unavailableVideoIds, <String>['v2_dead']);
    expect(analysis.duplicateItemIds, <String>['v1_dup']);
    expect(analysis.emptyCollectionIds, <String>['yt_empty']);
    expect(analysis.duplicateCollectionGroups, <String, List<String>>{
      'yt_1': <String>['yt_1_dup'],
    });
    expect(
      analysis.cleanableUrls['v1'],
      'https://www.youtube.com/watch?v=1xipg02Wu8s',
    );
    expect(analysis.sortableCollectionCount, 2);

    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeUnavailableVideos,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeDuplicateItems,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.cleanTrackingUrls,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeEmptyCollections,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.mergeDuplicateCollections,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.sortBySourceAndLock,
      ),
      3,
    );

    expect(provider.sortMode(BookmarkSection.youtube), BookmarkSort.manual);
    provider.selectCollection(BookmarkSection.youtube, 'yt_1');
    final finalItems = provider.visibleItems(BookmarkSection.youtube);
    expect(finalItems.map((i) => i.subtitle).toList(), <String>[
      'Alpha Channel',
      'Beta Channel',
      'Zeta Channel',
    ]);
    expect(finalItems.last.url, 'https://www.youtube.com/watch?v=1xipg02Wu8s');

    // Cancel reverts all cleanup actions cleanly.
    provider.cancelChanges(BookmarkSection.youtube);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isFalse);
    expect(provider.collectionsFor(BookmarkSection.youtube).length, 4);
    expect(provider.totalItemsForSection(BookmarkSection.youtube), 6);
  });

  test('Chrome cleanup strips tracking params, skips localhost for HTTPS upgrade, protects roots, and removes nested empty folders', () {
    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'chr_bar',
          section: BookmarkSection.chrome,
          title: 'Bookmarks Bar',
          externalId: '1',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'chr_empty_parent',
          section: BookmarkSection.chrome,
          parentId: 'chr_bar',
          title: 'Empty Parent',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'chr_empty_child',
          section: BookmarkSection.chrome,
          parentId: 'chr_empty_parent',
          title: 'Empty Child',
          order: 2,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'chr_other',
          section: BookmarkSection.chrome,
          title: 'Other Bookmarks',
          externalId: '2',
          order: 3,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'b1',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Docs',
          url: 'http://dart.dev/guides?utm_source=x&tab=api',
          subtitle: 'dart.dev',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b1_dup',
          section: BookmarkSection.chrome,
          collectionId: 'chr_other',
          title: 'Docs Copy',
          url: 'https://dart.dev/guides/?tab=api&fbclid=123',
          subtitle: 'dart.dev',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b_local',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Local Dev',
          url: 'http://localhost:8080/admin',
          subtitle: 'localhost',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    final analysis = provider.analyzeCleanup(BookmarkSection.chrome);
    expect(analysis.duplicateItemIds, <String>['b1_dup']);
    expect(
      analysis.emptyCollectionIds,
      containsAll(<String>['chr_empty_parent', 'chr_empty_child']),
    );
    expect(analysis.emptyCollectionIds, isNot(contains('chr_other')));
    expect(analysis.cleanableUrls['b1'], 'http://dart.dev/guides?tab=api');
    expect(analysis.upgradableHttpUrls, <String, String>{
      'b1': 'https://dart.dev/guides?utm_source=x&tab=api',
    });
    expect(analysis.upgradableHttpUrls.containsKey('b_local'), isFalse);
    // Both URLs have multiple suggestions. Each bookmark counts once.
    expect(analysis.totalActionableCount, 4);
    provider.runCleanupAction(BookmarkSection.chrome, CleanupActionId.upgradeHttpToHttps);
    expect(provider.workingItems.first.url, 'https://dart.dev/guides?utm_source=x&tab=api');

    provider.runCleanupAction(
      BookmarkSection.chrome,
      CleanupActionId.removeEmptyCollections,
    );
    provider.runCleanupAction(
      BookmarkSection.chrome,
      CleanupActionId.cleanTrackingUrls,
    );
    provider.runCleanupAction(
      BookmarkSection.chrome,
      CleanupActionId.upgradeHttpToHttps,
    );

    expect(
      provider.collectionsFor(BookmarkSection.chrome).map((c) => c.id),
      <String>['chr_bar', 'chr_other'],
    );
    expect(
      provider.visibleItems(BookmarkSection.chrome).first.url,
      'https://dart.dev/guides?tab=api',
    );
  });

  test('strictly limits cleanup analysis and actions to the selected playlist, and applies to all when All items is selected', () {
    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_a',
          section: BookmarkSection.youtube,
          title: 'Playlist A',
          externalId: 'PL_A',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_b',
          section: BookmarkSection.youtube,
          title: 'Playlist B',
          externalId: 'PL_B',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_b_dup',
          section: BookmarkSection.youtube,
          title: 'playlist b',
          externalId: 'PL_B2',
          order: 2,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_empty',
          section: BookmarkSection.youtube,
          title: 'Empty List',
          externalId: 'PL_EMPTY',
          order: 3,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'a1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_a',
          title: 'A Video',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s&si=trackA',
          subtitle: 'Zeta Channel',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'a1_dup',
          section: BookmarkSection.youtube,
          collectionId: 'yt_a',
          title: 'A Video Dup',
          url: 'https://youtu.be/1xipg02Wu8s',
          subtitle: 'Zeta Channel',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'a_dead',
          section: BookmarkSection.youtube,
          collectionId: 'yt_a',
          title: 'Deleted video',
          url: 'https://www.youtube.com/watch?v=dElEtEd000A',
          subtitle: 'YouTube',
          order: 2,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'a_alpha',
          section: BookmarkSection.youtube,
          collectionId: 'yt_a',
          title: 'A Alpha',
          url: 'https://www.youtube.com/watch?v=984RYn8d4_M',
          subtitle: 'Alpha Channel',
          order: 3,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_b',
          title: 'B Video',
          url: 'https://www.youtube.com/watch?v=K6J1A7b9Q2s&si=trackB',
          subtitle: 'Zeta Channel',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b1_dup',
          section: BookmarkSection.youtube,
          collectionId: 'yt_b',
          title: 'B Video Dup',
          url: 'https://youtu.be/K6J1A7b9Q2s',
          subtitle: 'Zeta Channel',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b_dead',
          section: BookmarkSection.youtube,
          collectionId: 'yt_b',
          title: 'Private video',
          url: 'https://www.youtube.com/watch?v=PrIvAtE000B',
          subtitle: 'YouTube',
          order: 2,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'b_alpha',
          section: BookmarkSection.youtube,
          collectionId: 'yt_b',
          title: 'B Alpha',
          url: 'https://www.youtube.com/watch?v=mV4jF3kL8pQ',
          subtitle: 'Alpha Channel',
          order: 3,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    provider.selectCollection(BookmarkSection.youtube, 'yt_a');
    final scopedAnalysis = provider.analyzeCleanup(BookmarkSection.youtube);
    expect(scopedAnalysis.unavailableVideoIds, <String>['a_dead']);
    expect(scopedAnalysis.duplicateItemIds, <String>['a1_dup']);
    expect(scopedAnalysis.cleanableUrls.keys.toList(), <String>[
      'a1',
      'a1_dup',
    ]);
    expect(scopedAnalysis.emptyCollectionIds, isEmpty);
    expect(scopedAnalysis.duplicateCollectionGroups, isEmpty);
    expect(scopedAnalysis.sortableCollectionCount, 1);

    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeUnavailableVideos,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeDuplicateItems,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.cleanTrackingUrls,
      ),
      1,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.mergeDuplicateCollections,
      ),
      0,
    );
    expect(
      provider.runCleanupAction(
        BookmarkSection.youtube,
        CleanupActionId.removeEmptyCollections,
      ),
      0,
    );

    // Playlist B, its duplicate playlist, and Empty List remain untouched.
    provider.selectCollection(BookmarkSection.youtube, null);
    final allAnalysis = provider.analyzeCleanup(BookmarkSection.youtube);
    expect(allAnalysis.unavailableVideoIds, <String>['b_dead']);
    expect(allAnalysis.duplicateItemIds, <String>['b1_dup']);
    expect(allAnalysis.cleanableUrls.keys.toList(), <String>['b1', 'b1_dup']);
    expect(allAnalysis.emptyCollectionIds, <String>['yt_b_dup', 'yt_empty']);
    expect(allAnalysis.duplicateCollectionGroups, <String, List<String>>{
      'yt_b': <String>['yt_b_dup'],
    });
  });

  test('mergeCollections merges 2+ playlists with deduplication, deleteSources modes, and Cancel rollback', () {
    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_1',
          section: BookmarkSection.youtube,
          title: 'Alpha',
          externalId: 'PL_1',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_2',
          section: BookmarkSection.youtube,
          title: 'Beta',
          externalId: 'PL_2',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_3',
          section: BookmarkSection.youtube,
          title: 'Gamma',
          externalId: 'PL_3',
          order: 2,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'v1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Video 1',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
          subtitle: 'Flutter',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v2_dup',
          section: BookmarkSection.youtube,
          collectionId: 'yt_2',
          title: 'Video 1 Copy',
          url: 'https://youtu.be/1xipg02Wu8s',
          subtitle: 'Flutter',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v2_unique',
          section: BookmarkSection.youtube,
          collectionId: 'yt_2',
          title: 'Video 2',
          url: 'https://www.youtube.com/watch?v=984RYn8d4_M',
          subtitle: 'Dart',
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v3_unique',
          section: BookmarkSection.youtube,
          collectionId: 'yt_3',
          title: 'Video 3',
          url: 'https://www.youtube.com/watch?v=K6J1A7b9Q2s',
          subtitle: 'Systems',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    // Copy merge keeping sources intact
    final copiedCount = provider.mergeCollections(
      section: BookmarkSection.youtube,
      sourceCollectionIds: const <String>['yt_2', 'yt_3'],
      targetCollectionId: 'yt_1',
      deleteSources: false,
    );
    expect(copiedCount, 2);
    expect(provider.collectionsFor(BookmarkSection.youtube).length, 3);
    expect(provider.itemCountForCollection('yt_1'), 3);
    expect(provider.itemCountForCollection('yt_2'), 2);
    expect(provider.itemCountForCollection('yt_3'), 1);

    provider.cancelChanges(BookmarkSection.youtube);
    expect(provider.itemCountForCollection('yt_1'), 1);

    // Destructive merge deleting sources
    final mergedCount = provider.mergeCollections(
      section: BookmarkSection.youtube,
      sourceCollectionIds: const <String>['yt_2', 'yt_3'],
      targetCollectionId: 'yt_1',
      deleteSources: true,
    );
    expect(mergedCount, 2);
    expect(
      provider.collectionsFor(BookmarkSection.youtube).map((c) => c.id),
      <String>['yt_1'],
    );
    expect(provider.itemCountForCollection('yt_1'), 3);
    expect(provider.selectedCollectionId(BookmarkSection.youtube), 'yt_1');
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isTrue);

    provider.cancelChanges(BookmarkSection.youtube);
    expect(provider.collectionsFor(BookmarkSection.youtube).length, 3);
    expect(provider.totalItemsForSection(BookmarkSection.youtube), 4);
    expect(provider.hasPendingChangesFor(BookmarkSection.youtube), isFalse);
  });

  test('handles legacy non-UTF-8 percent-encoded and non-HTTP bookmark URLs without throwing', () {
    const legacyCp1251Url = 'https://forum.example.ru/search?q=%CF%F0%E8%E2%E5%F2';
    const malformedPctUrl = 'https://example.com/page?x=100%';
    const badYouTubePathUrl =
        'https://www.youtube.com/%CF%F0%E8%E2%E5%F2?v=abc12345678&bad=%CF';
    const jsBookmarkUrl = 'javascript:void(0)';
    const chromeInternalUrl = 'chrome://settings';

    expect(
      WorkspaceCleanupService.cleanUrl(
        legacyCp1251Url,
        section: BookmarkSection.chrome,
      ),
      legacyCp1251Url,
    );
    expect(
      WorkspaceCleanupService.cleanUrl(
        malformedPctUrl,
        section: BookmarkSection.chrome,
      ),
      malformedPctUrl,
    );
    expect(
      WorkspaceCleanupService.tryUpgradeHttpToHttps(
        'http://forum.example.ru/search?q=%CF%F0%E8%E2%E5%F2',
      ),
      'https://forum.example.ru/search?q=%CF%F0%E8%E2%E5%F2',
    );
    expect(WorkspaceCleanupService.tryUpgradeHttpToHttps(jsBookmarkUrl), isNull);
    expect(
      UrlUtils.extractHost(legacyCp1251Url),
      'forum.example.ru',
    );
    expect(UrlUtils.extractYouTubeVideoId(badYouTubePathUrl), isNull);
    expect(UrlUtils.extractYouTubePlaylistId(legacyCp1251Url), isNull);

    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
    provider.loadInitialSnapshot(
      collections: <BookmarkCollection>[
        BookmarkCollection(
          id: 'chr_bar',
          section: BookmarkSection.chrome,
          title: 'Bookmarks Bar',
          externalId: '1',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      items: <BookmarkItem>[
        BookmarkItem(
          id: 'u_cp1251',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Legacy Search',
          url: legacyCp1251Url,
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'u_bad_pct',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Percent Bug',
          url: malformedPctUrl,
          order: 1,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'u_js',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Bookmarklet',
          url: jsBookmarkUrl,
          order: 2,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'u_chrome',
          section: BookmarkSection.chrome,
          collectionId: 'chr_bar',
          title: 'Settings',
          url: chromeInternalUrl,
          order: 3,
          addedAt: now,
          updatedAt: now,
        ),
      ],
    );

    final analysis = provider.analyzeCleanup(BookmarkSection.chrome);
    expect(analysis.duplicateItemIds, isEmpty);
    expect(
      WorkspaceCleanupService.canonicalDedupeKey(
        provider.visibleItems(BookmarkSection.chrome).first,
      ),
      legacyCp1251Url.toLowerCase(),
    );
  });
}
