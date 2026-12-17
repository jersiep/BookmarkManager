import 'dart:convert';
import 'dart:io';

import 'package:bookmark_manager/services/chrome_local_reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('ChromeLocalReader.isPermissionError', () {
    const reader = ChromeLocalReader();

    test('recognizes PathAccessException and EPERM/EACCES FileSystemException', () {
      expect(
        reader.isPermissionError(
          const PathAccessException('/tmp/Chrome', OSError('Operation not permitted', 1)),
        ),
        isTrue,
      );
      expect(
        reader.isPermissionError(
          const FileSystemException(
            'Cannot open file',
            '/tmp/Bookmarks',
            OSError('Operation not permitted', 1),
          ),
        ),
        isTrue,
      );
      expect(
        reader.isPermissionError(
          const FileSystemException(
            'Permission denied',
            '/tmp/Bookmarks',
            OSError('Permission denied', 13),
          ),
        ),
        isTrue,
      );
      expect(
        reader.isPermissionError(
          const FileSystemException(
            'Cannot open file',
            '/tmp/Bookmarks',
            OSError('No such file or directory', 2),
          ),
        ),
        isFalse,
      );
      expect(reader.isPermissionError(StateError('other')), isFalse);
    });
  });

  group('ChromeLocalReader.discoverProfilesInPath', () {
    late Directory tempRoot;
    const reader = ChromeLocalReader();

    const sampleBookmarks = '''
{
  "checksum": "abc",
  "roots": {
    "bookmark_bar": {
      "children": [
        {
          "date_added": "13350000000000000",
          "guid": "1",
          "id": "2",
          "name": "Dart",
          "type": "url",
          "url": "https://dart.dev/"
        }
      ],
      "date_added": "13350000000000000",
      "guid": "0",
      "id": "1",
      "name": "Bookmarks bar",
      "type": "folder"
    },
    "other": { "children": [], "id": "3", "name": "Other bookmarks", "type": "folder" },
    "synced": { "children": [], "id": "4", "name": "Mobile bookmarks", "type": "folder" }
  },
  "version": 1
}
''';

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('chrome_reader_test_');
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('discovers all profiles and emails from a Chrome User Data directory', () async {
      final chromeDir = Directory(p.join(tempRoot.path, 'Google', 'Chrome'));
      final defaultDir = Directory(p.join(chromeDir.path, 'Default'));
      final profile1Dir = Directory(p.join(chromeDir.path, 'Profile 1'));
      await defaultDir.create(recursive: true);
      await profile1Dir.create(recursive: true);

      await File(p.join(chromeDir.path, 'Local State')).writeAsString(
        jsonEncode(<String, dynamic>{
          'profile': <String, dynamic>{
            'info_cache': <String, dynamic>{
              'Default': <String, dynamic>{'user_name': 'main@example.com'},
              'Profile 1': <String, dynamic>{'user_name': 'work@example.com'},
            },
          },
        }),
      );
      await File(p.join(defaultDir.path, 'Bookmarks')).writeAsString(sampleBookmarks);
      await File(p.join(profile1Dir.path, 'Bookmarks')).writeAsString(sampleBookmarks);

      final result = await reader.discoverProfilesInPath(chromeDir.path);
      expect(result.accessDenied, isFalse);
      expect(result.profiles, hasLength(2));

      final byDir = {for (final p in result.profiles) p.profileDirName: p};
      expect(byDir['Default']?.email, 'main@example.com');
      expect(byDir['Default']?.browserName, 'Google Chrome');
      expect(byDir['Profile 1']?.email, 'work@example.com');
    });

    test('discovers profile when selecting a single profile folder', () async {
      final chromeDir = Directory(p.join(tempRoot.path, 'Google', 'Chrome'));
      final defaultDir = Directory(p.join(chromeDir.path, 'Default'));
      await defaultDir.create(recursive: true);
      await File(p.join(chromeDir.path, 'Local State')).writeAsString(
        jsonEncode(<String, dynamic>{
          'profile': <String, dynamic>{
            'info_cache': <String, dynamic>{
              'Default': <String, dynamic>{'user_name': 'solo@example.com'},
            },
          },
        }),
      );
      await File(p.join(defaultDir.path, 'Bookmarks')).writeAsString(sampleBookmarks);

      final result = await reader.discoverProfilesInPath(defaultDir.path);
      expect(result.accessDenied, isFalse);
      expect(result.profiles, hasLength(1));
      expect(result.profiles.single.email, 'solo@example.com');
      expect(
        result.profiles.single.path,
        p.join(defaultDir.path, 'Bookmarks'),
      );
    });

    test('discovers profile when selecting a Bookmarks file directly', () async {
      final defaultDir = Directory(p.join(tempRoot.path, 'Default'));
      await defaultDir.create(recursive: true);
      final bookmarksFile = File(p.join(defaultDir.path, 'Bookmarks'));
      await bookmarksFile.writeAsString(sampleBookmarks);

      final result = await reader.discoverProfilesInPath(bookmarksFile.path);
      expect(result.accessDenied, isFalse);
      expect(result.profiles, hasLength(1));
      expect(result.profiles.single.path, bookmarksFile.path);
      expect(result.profiles.single.profileDirName, 'Default');
    });

    test('returns empty list without error for empty folder', () async {
      final result = await reader.discoverProfilesInPath(tempRoot.path);
      expect(result.accessDenied, isFalse);
      expect(result.profiles, isEmpty);
    });
  });
}
