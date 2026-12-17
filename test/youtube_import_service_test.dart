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
  });
}
