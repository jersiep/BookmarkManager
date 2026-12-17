import 'dart:convert';

import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/chrome_bookmark_parser.dart';
import 'package:bookmark_manager/utils/date_format_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = ChromeBookmarkParser();

  group('ChromeBookmarkParser', () {
    test('converts WebKit timestamps round-trip', () {
      // 13300000000000000 microseconds since 1601-01-01
      final dt = DateFormatUtils.fromChromeWebKitTimestamp('13300000000000000');
      expect(dt, isNotNull);
      expect(dt!.year, 2022);
      final encoded = DateFormatUtils.toChromeWebKitTimestamp(dt);
      expect(encoded, '13300000000000000');
    });

    test('parses nested Chrome Bookmarks JSON and serializes back', () {
      const sampleJson = '''
{
  "checksum": "abc",
  "roots": {
    "bookmark_bar": {
      "children": [
        {
          "date_added": "13350000000000000",
          "id": "10",
          "name": "Flutter Docs",
          "type": "url",
          "url": "https://docs.flutter.dev/"
        },
        {
          "children": [
            {
              "date_added": "13360000000000000",
              "id": "12",
              "name": "Dart Pub",
              "type": "url",
              "url": "https://pub.dev/"
            }
          ],
          "date_added": "13355000000000000",
          "date_modified": "13360000000000000",
          "id": "11",
          "name": "Dev Tools",
          "type": "folder"
        }
      ],
      "date_added": "13340000000000000",
      "date_modified": "13360000000000000",
      "id": "1",
      "name": "Bookmarks Bar",
      "type": "folder"
    },
    "other": {
      "children": [],
      "date_added": "13340000000000000",
      "date_modified": "0",
      "id": "2",
      "name": "Other Bookmarks",
      "type": "folder"
    },
    "synced": {
      "children": [],
      "date_added": "13340000000000000",
      "date_modified": "0",
      "id": "3",
      "name": "Mobile Bookmarks",
      "type": "folder"
    }
  },
  "version": 1
}
''';

      final parsed = parser.parseChromeJson(sampleJson);
      expect(parsed.collections.length, 2);
      expect(
        parsed.collections.every((c) => c.section == BookmarkSection.chrome),
        isTrue,
      );
      expect(parsed.collections[1].parentId, parsed.collections[0].id);
      expect(parsed.items.length, 2);
      expect(parsed.items[0].subtitle, 'docs.flutter.dev');
      expect(parsed.items[1].collectionId, parsed.collections[1].id);

      final reserialized = parser.serializeChromeJson(
        collections: parsed.collections,
        items: parsed.items,
        originalJson: sampleJson,
      );
      final decoded = jsonDecode(reserialized) as Map<String, dynamic>;
      expect(decoded['version'], 1);
      expect(decoded['checksum'], isNotEmpty);

      final reparsed = parser.parseChromeJson(reserialized);
      expect(reparsed.collections.length, 2);
      expect(reparsed.items.length, 2);
      expect(
        reparsed.items.map((e) => e.url),
        containsAll(<String>['https://docs.flutter.dev/', 'https://pub.dev/']),
      );
    });

    test('parses Local State profile email mapping', () {
      const localState = '''
{
  "profile": {
    "info_cache": {
      "Default": { "user_name": "alice@example.com" },
      "Profile 1": { "user_name": "bob@example.com" },
      "Profile 2": { "user_name": "" }
    }
  }
}
''';
      final map = parser.extractProfileEmailsFromLocalState(localState);
      expect(map, <String, String>{
        'Default': 'alice@example.com',
        'Profile 1': 'bob@example.com',
      });
    });

    test('parses and exports Netscape HTML bookmarks round-trip', () {
      const html = '''
<!DOCTYPE NETSCAPE-Bookmark-file-1>
<TITLE>Bookmarks</TITLE>
<H1>Bookmarks</H1>
<DL><p>
    <DT><H3 ADD_DATE="1700000000" LAST_MODIFIED="1700000100">Tech &amp; Docs</H3>
    <DL><p>
        <DT><A HREF="https://flutter.dev/" ADD_DATE="1700000050">Flutter &quot;Official&quot;</A>
    </DL><p>
</DL><p>
''';
      final parsed = parser.parseNetscapeHtml(html);
      expect(parsed.collections.length, 1);
      expect(parsed.collections.first.title, 'Tech & Docs');
      expect(parsed.items.length, 1);
      expect(parsed.items.first.title, 'Flutter "Official"');
      expect(parsed.items.first.url, 'https://flutter.dev/');

      final exported = parser.exportNetscapeHtml(
        parsed.collections,
        parsed.items,
      );
      expect(exported, contains('Tech &amp; Docs'));
      expect(exported, contains('https://flutter.dev/'));
    });
  });
}
