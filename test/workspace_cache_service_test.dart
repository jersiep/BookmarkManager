import 'dart:io';

import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/services/workspace_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late WorkspaceCacheService cacheService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('bm_workspace_cache_test_');
    cacheService = WorkspaceCacheService(
      cacheDirectoryResolver: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('save and load round-trip preserves user, collections, and items', () async {
    final now = DateTime.utc(2026, 4, 1, 10, 30);
    const user = AuthUser(
      id: 'user_cache_1',
      email: 'cached@example.com',
      displayName: 'Cached User',
      youtubeEnabled: true,
      chromeEnabled: true,
      youtubeChannelTitle: 'My Channel',
      chromeProfileLabel: 'Chrome — Default',
    );
    final collections = <BookmarkCollection>[
      BookmarkCollection(
        id: 'yt_pl_1',
        section: BookmarkSection.youtube,
        title: 'Liked Videos',
        externalId: 'LL',
        order: 0,
        createdAt: now,
        updatedAt: now,
      ),
      BookmarkCollection(
        id: 'chr_bar',
        section: BookmarkSection.chrome,
        title: 'Bookmarks Bar',
        order: 0,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final items = <BookmarkItem>[
      BookmarkItem(
        id: 'v_1',
        section: BookmarkSection.youtube,
        collectionId: 'yt_pl_1',
        title: 'Flutter Dev',
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        subtitle: 'Google',
        tags: const <String>['flutter', 'dart'],
        order: 0,
        addedAt: now,
        updatedAt: now,
        externalId: 'PI_1',
      ),
      BookmarkItem(
        id: 'b_1',
        section: BookmarkSection.chrome,
        collectionId: 'chr_bar',
        title: 'Dart SDK',
        url: 'https://dart.dev/',
        subtitle: 'dart.dev',
        order: 0,
        addedAt: now,
        updatedAt: now,
      ),
    ];

    await cacheService.save(
      CachedWorkspaceSnapshot(
        user: user,
        collections: collections,
        items: items,
        cachedAt: now,
      ),
    );

    final raw = await tempDir.listSync().whereType<File>().single.readAsString();
    expect(raw, isNot(contains(user.email)));
    expect(raw, isNot(contains('chromeProfilePath')));
    final loaded = await cacheService.load(user);
    expect(loaded, isNotNull);
    expect(loaded!.schemaVersion, CachedWorkspaceSnapshot.currentSchemaVersion);
    expect(loaded.user, user);
    expect(loaded.collections, collections);
    expect(loaded.items, items);
    expect(loaded.cachedAt, now);

    expect(await cacheService.load(user.copyWith(id:'different_user')), isNull);

    await Future.wait([cacheService.save(loaded), cacheService.clear(user.id)]);
    expect(await cacheService.load(user), isNull);
  });

  test('returns null for corrupt cache JSON and skips saving demo user', () async {
    const demoUser = AuthUser(
      id: 'demo_user',
      email: 'demo@bookmark.manager',
      displayName: 'Demo',
      isDemo: true,
    );
    await cacheService.save(
      CachedWorkspaceSnapshot(
        user: demoUser,
        collections: const <BookmarkCollection>[],
        items: const <BookmarkItem>[],
        cachedAt: DateTime.utc(2026, 4, 1),
      ),
    );
    expect(tempDir.listSync(), isEmpty);

    const realUser = AuthUser(
      id: 'corrupt_user',
      email: 'corrupt@example.com',
      displayName: 'Corrupt',
    );
    await cacheService.save(
      CachedWorkspaceSnapshot(
        user: realUser,
        collections: const <BookmarkCollection>[],
        items: const <BookmarkItem>[],
        cachedAt: DateTime.utc(2026, 4, 1),
      ),
    );
    final files = tempDir.listSync().whereType<File>().toList();
    expect(files.length, 1);
    await File(p.join(files.first.path)).writeAsString('{not valid json');

    expect(await cacheService.load(realUser), isNull);
  });
}
