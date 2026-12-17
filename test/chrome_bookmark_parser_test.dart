import 'dart:convert';
import 'dart:typed_data';

import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/chrome_bookmark_parser.dart';
import 'package:bookmark_manager/utils/date_format_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = ChromeBookmarkParser();

  group('ChromeBookmarkParser', () {
    test('a missing bar cannot duplicate Other Bookmarks on export', () {
      const source =
          '{"roots":{"other":{"id":"2","name":"Other","children":[{"type":"url","name":"Link","id":"5","url":"https://example.com"}]}}}';
      final parsed = parser.parseChromeJson(source);
      final exported = parser.serializeChromeJson(
        collections: parsed.collections,
        items: parsed.items,
      );
      expect(parser.parseChromeJson(exported).items.single.title, 'Link');
      expect(
        () => parser.serializeChromeJson(collections: [], items: parsed.items),
        throwsFormatException,
      );
    });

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

    test(
      'preserves guid/meta_info, does not duplicate synced into other, computes UTF-16LE MD5 checksum, and deduplicates corrupted IDs',
      () {
        const sampleWithSyncedAndMeta = '''
{
  "checksum": "old",
  "roots": {
    "bookmark_bar": {
      "children": [
        {
          "date_added": "13350000000000000",
          "date_last_used": "13350000000000000",
          "guid": "11111111-1111-4111-8111-111111111111",
          "id": "10",
          "meta_info": { "last_visited_desktop": "13350000000000000" },
          "name": "Бар",
          "type": "url",
          "url": "https://bar.example.com/"
        }
      ],
      "date_added": "13340000000000000",
      "date_modified": "13360000000000000",
      "guid": "0bc5d13f-2cba-5d74-951f-3f233fe6c908",
      "id": "1",
      "name": "Панель закладок",
      "type": "folder"
    },
    "other": {
      "children": [
        {
          "date_added": "13350000000000000",
          "guid": "22222222-2222-4222-8222-222222222222",
          "id": "20",
          "name": "Other Item",
          "type": "url",
          "url": "https://other.example.com/"
        }
      ],
      "date_added": "13340000000000000",
      "date_modified": "0",
      "guid": "82b081ec-3dd3-529c-8475-ab6c344590dd",
      "id": "2",
      "name": "Другие закладки",
      "type": "folder"
    },
    "synced": {
      "children": [
        {
          "date_added": "13350000000000000",
          "guid": "33333333-3333-4333-8333-333333333333",
          "id": "30",
          "name": "Mobile Item",
          "type": "url",
          "url": "https://mobile.example.com/"
        }
      ],
      "date_added": "13340000000000000",
      "date_modified": "0",
      "guid": "4cf2e351-0e85-532b-bb37-df045d8f8d0f",
      "id": "3",
      "name": "Мобильные закладки",
      "type": "folder"
    }
  },
  "version": 1
}
''';

        final parsed = parser.parseChromeJson(sampleWithSyncedAndMeta);
        expect(parsed.collections.length, 3);
        expect(parsed.items.length, 3);

        // Add one brand-new bookmark inside bookmark_bar.
        final now = DateTime.utc(2026, 12, 17);
        final updatedItems = <BookmarkItem>[
          ...parsed.items,
          BookmarkItem(
            id: 'chr_new_1',
            section: BookmarkSection.chrome,
            collectionId: parsed.collections.first.id,
            title: 'Новый сайт',
            url: 'https://new.example.com/',
            order: 1,
            addedAt: now,
            updatedAt: now,
          ),
        ];

        final serialized = parser.serializeChromeJson(
          collections: parsed.collections,
          items: updatedItems,
          originalJson: sampleWithSyncedAndMeta,
        );
        final decoded = jsonDecode(serialized) as Map<String, dynamic>;
        final roots = decoded['roots'] as Map<String, dynamic>;
        final otherChildren =
            (roots['other'] as Map<String, dynamic>)['children'] as List;

        // `other` must NOT contain `synced` (`Мобильные закладки`).
        expect(
          otherChildren.any(
            (c) => (c as Map<String, dynamic>)['name'] == 'Мобильные закладки',
          ),
          isFalse,
        );

        // Verify all IDs are unique, guids are present, and meta_info survived.
        final seenIds = <String>{};
        void checkNode(Map<String, dynamic> node) {
          final id = node['id'] as String;
          expect(seenIds.add(id), isTrue, reason: 'Duplicate node id: $id');
          expect((node['guid'] as String?)?.isNotEmpty, isTrue);
          if (id == '10') {
            expect(node['meta_info'], isA<Map<String, dynamic>>());
            expect(
              node['guid'],
              '11111111-1111-4111-8111-111111111111',
            );
          }
          final children = node['children'];
          if (children is List) {
            for (final c in children) {
              checkNode(c as Map<String, dynamic>);
            }
          }
        }

        for (final key in const <String>['bookmark_bar', 'other', 'synced']) {
          checkNode(roots[key] as Map<String, dynamic>);
        }
        expect(seenIds.length, 7);

        // Verify exact Chromium UTF-16LE MD5 checksum.
        final digest = AccumulatorSink<Digest>();
        final sink = md5.startChunkedConversion(digest);
        void updateChecksum(Map<String, dynamic> node) {
          sink.add(utf8.encode(node['id'] as String));
          final name = node['name'] as String;
          final utf16 = Uint8List(name.codeUnits.length * 2);
          for (var i = 0; i < name.codeUnits.length; i++) {
            final u = name.codeUnits[i];
            utf16[i * 2] = u & 0xFF;
            utf16[i * 2 + 1] = (u >> 8) & 0xFF;
          }
          sink.add(utf16);
          if (node['type'] == 'url') {
            sink.add(utf8.encode('url'));
            sink.add(utf8.encode(node['url'] as String));
          } else {
            sink.add(utf8.encode('folder'));
            for (final c in (node['children'] as List)) {
              updateChecksum(c as Map<String, dynamic>);
            }
          }
        }

        for (final key in const <String>['bookmark_bar', 'other', 'synced']) {
          updateChecksum(roots[key] as Map<String, dynamic>);
        }
        sink.close();
        expect(decoded['checksum'], digest.events.single.toString());

        // Defensive parse test: duplicated `synced` inside `other` must deduplicate IDs.
        final corrupted = Map<String, dynamic>.from(decoded);
        final corruptedRoots = Map<String, dynamic>.from(roots);
        final corruptedOther = Map<String, dynamic>.from(
          corruptedRoots['other'] as Map<String, dynamic>,
        );
        corruptedOther['children'] = <dynamic>[
          ...otherChildren,
          corruptedRoots['synced'],
        ];
        corruptedRoots['other'] = corruptedOther;
        corrupted['roots'] = corruptedRoots;

        final reparsed = parser.parseChromeJson(jsonEncode(corrupted));
        expect(
          reparsed.collections.map((BookmarkCollection c) => c.id).toSet().length,
          reparsed.collections.length,
        );
        expect(
          reparsed.items.map((BookmarkItem i) => i.id).toSet().length,
          reparsed.items.length,
        );
      },
    );
  });
}
