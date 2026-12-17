import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/youtube_import_service.dart';
import 'package:bookmark_manager/utils/url_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const importService = YouTubeImportService();

  group('UrlUtils & YouTubeImportService', () {
    test('extracts YouTube video IDs from all common URL formats', () {
      expect(
        UrlUtils.extractYouTubeVideoId(
          'https://www.youtube.com/watch?v=1xipg02Wu8s&t=42s',
        ),
        '1xipg02Wu8s',
      );
      expect(
        UrlUtils.extractYouTubeVideoId('https://youtu.be/984RYn8d4_M?si=xyz'),
        '984RYn8d4_M',
      );
      expect(
        UrlUtils.extractYouTubeVideoId(
          'https://www.youtube.com/shorts/K6J1A7b9Q2s',
        ),
        'K6J1A7b9Q2s',
      );
      expect(
        UrlUtils.extractYouTubeVideoId(
          'https://www.youtube.com/live/mV4jF3kL8pQ',
        ),
        'mV4jF3kL8pQ',
      );
      expect(UrlUtils.extractYouTubeVideoId('rT2wP9nV4xY'), 'rT2wP9nV4xY');
    });

    test('rejects lookalike domains and unrelated list parameters', () {
      for (final host in ['notyoutube.com', 'youtube.com.example.org']) {
        final url = 'https://$host/watch?v=1xipg02Wu8s&list=PL123';
        expect(UrlUtils.extractYouTubeVideoId(url), isNull);
        expect(UrlUtils.extractYouTubePlaylistId(url), isNull);
      }
    });

    test('extracts YouTube playlist IDs', () {
      expect(
        UrlUtils.extractYouTubePlaylistId(
          'https://www.youtube.com/playlist?list=PL1234567890abcdef',
        ),
        'PL1234567890abcdef',
      );
      expect(
        UrlUtils.extractYouTubePlaylistId('PL_DEMO_FLUTTER'),
        'PL_DEMO_FLUTTER',
      );
    });

    test('parses Google Takeout CSV playlist', () {
      const csv = '''
Video ID,Playlist Video Creation Timestamp
1xipg02Wu8s,2026-06-15T10:20:30Z
984RYn8d4_M,2026-07-01T12:00:00Z
''';
      final result = importService.parseTakeoutCsv(
        csv,
        playlistTitle: 'My Takeout List',
      );
      expect(result.collection.title, 'My Takeout List');
      expect(result.items.length, 2);
      expect(
        result.items[0].url,
        'https://www.youtube.com/watch?v=1xipg02Wu8s',
      );
      expect(result.items[0].addedAt.year, 2026);
    });

    test('parses bulk URL lines with optional titles', () {
      const raw = '''
Flutter Architecture | https://youtu.be/1xipg02Wu8s
https://www.youtube.com/watch?v=984RYn8d4_M
''';
      final items = importService.parseUrlLines(raw, collectionId: 'col_1');
      expect(items.length, 2);
      expect(items[0].title, 'Flutter Architecture');
      expect(items[1].url, 'https://www.youtube.com/watch?v=984RYn8d4_M');
    });

    test('round-trips YouTube collections and items via JSON backup', () {
      final now = DateTime.utc(2026, 7, 1, 12);
      final collections = <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_1',
          section: BookmarkSection.youtube,
          title: 'Flutter Deep Dives',
          description: 'Architecture talks',
          externalId: 'PL_REMOTE_1',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_2',
          section: BookmarkSection.youtube,
          title: 'Systems',
          externalId: 'PL_REMOTE_2',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final items = <BookmarkItem>[
        BookmarkItem(
          id: 'v1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'Impeller Internals',
          url: 'https://www.youtube.com/watch?v=984RYn8d4_M',
          subtitle: 'Google Developers',
          notes: 'Rendering pipeline notes',
          tags: const <String>['flutter', 'impeller'],
          order: 0,
          addedAt: now,
          updatedAt: now,
          durationSeconds: 1865,
          externalId: 'PI_REMOTE_1',
        ),
        BookmarkItem(
          id: 'v2',
          section: BookmarkSection.youtube,
          collectionId: 'yt_2',
          title: 'Wayland Talk',
          url: 'https://www.youtube.com/watch?v=mV4jF3kL8pQ',
          subtitle: 'Linux Foundation',
          order: 0,
          addedAt: now,
          updatedAt: now,
          externalId: 'PI_REMOTE_2',
        ),
      ];

      final rawJson = importService.exportYouTubeJson(
        collections: collections,
        items: items,
      );
      final parsed = importService.parseYouTubeJson(rawJson);

      expect(parsed.collections.length, 2);
      expect(parsed.collections[0].title, 'Flutter Deep Dives');
      expect(parsed.collections[0].description, 'Architecture talks');
      expect(parsed.collections[0].externalId, isNull);

      expect(parsed.items.length, 2);
      expect(parsed.items[0].title, 'Impeller Internals');
      expect(parsed.items[0].subtitle, 'Google Developers');
      expect(parsed.items[0].notes, 'Rendering pipeline notes');
      expect(parsed.items[0].tags, <String>['flutter', 'impeller']);
      expect(parsed.items[0].durationSeconds, 1865);
      expect(parsed.items[0].externalId, isNull);
      expect(parsed.items[1].collectionId, 'yt_2');
    });

    test('round-trips multi-playlist YouTube CSV with commas and quotes', () {
      final now = DateTime.utc(2026, 8, 2, 15, 30);
      final collections = <BookmarkCollection>[
        BookmarkCollection(
          id: 'yt_1',
          section: BookmarkSection.youtube,
          title: 'Flutter, Dart & "UI"',
          order: 0,
          createdAt: now,
          updatedAt: now,
        ),
        BookmarkCollection(
          id: 'yt_2',
          section: BookmarkSection.youtube,
          title: 'Systems',
          order: 1,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final items = <BookmarkItem>[
        BookmarkItem(
          id: 'v1',
          section: BookmarkSection.youtube,
          collectionId: 'yt_1',
          title: 'State, "Widgets" & Architecture',
          url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
          subtitle: 'Flutter Official',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
        BookmarkItem(
          id: 'v2',
          section: BookmarkSection.youtube,
          collectionId: 'yt_2',
          title: 'OAuth 2.0 PKCE',
          url: 'https://www.youtube.com/watch?v=rT2wP9nV4xY',
          subtitle: 'Security Weekly',
          order: 0,
          addedAt: now,
          updatedAt: now,
        ),
      ];

      final csv = importService.exportTakeoutCsv(
        collections: collections,
        items: items,
      );
      final parsed = importService.parseTakeoutCsvMulti(
        csv,
        fallbackPlaylistTitle: 'Fallback',
      );

      expect(parsed.collections.length, 2);
      expect(parsed.collections[0].title, 'Flutter, Dart & "UI"');
      expect(parsed.collections[1].title, 'Systems');

      expect(parsed.items.length, 2);
      expect(parsed.items[0].title, 'State, "Widgets" & Architecture');
      expect(parsed.items[0].subtitle, 'Flutter Official');
      expect(parsed.items[0].addedAt, now);
      expect(parsed.items[0].collectionId, parsed.collections[0].id);
      expect(parsed.items[1].collectionId, parsed.collections[1].id);
    });
  });
}
