import 'dart:async';

import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/models/auth_user.dart';
import 'package:bookmark_manager/models/bookmark_collection.dart';
import 'package:bookmark_manager/models/bookmark_item.dart';
import 'package:bookmark_manager/models/bookmark_section.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const yt = BookmarkSection.youtube;
  const user = AuthUser(
    id: 'me',
    email: 'me@example.com',
    displayName: 'Me',
    youtubeEnabled: true,
  );
  final now = DateTime.utc(2026);
  final playlist = BookmarkCollection(
    id: 'a',
    externalId: 'PL_A',
    section: yt,
    title: 'A',
    order: 0,
    createdAt: now,
    updatedAt: now,
  );
  final video = BookmarkItem(
    id: 'v',
    externalId: 'entry',
    collectionId: 'a',
    section: yt,
    title: 'Video',
    url: 'https://www.youtube.com/watch?v=1xipg02Wu8s',
    thumbnailUrl: 'old-thumbnail',
    publishedAt: now,
    durationSeconds: 124,
    order: 0,
    addedAt: now,
    updatedAt: now,
  );
  const replacement = 'https://youtu.be/984RYn8d4_M';
  late BookmarkProvider provider;
  late List<RequestOptions> calls;
  late Map<int, int> failures;
  Completer<void>? pause;
  late bool omitId;

  setUp(() {
    calls = [];
    failures = {};
    pause = null;
    omitId = false;
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          calls.add(request);
          final n = calls.length;
          if (pause != null) await pause!.future;
          final status = failures[n];
          if (status != null) {
            handler.reject(
              DioException(
                requestOptions: request,
                type: status == 0
                    ? DioExceptionType.receiveTimeout
                    : DioExceptionType.badResponse,
                response: status == 0
                    ? null
                    : Response<void>(
                        requestOptions: request,
                        statusCode: status,
                      ),
              ),
            );
            return;
          }
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 200,
              data: request.method == 'GET'
                  ? {'items': []}
                  : {if (!omitId) 'id': 'remote$n'},
            ),
          );
        },
      ),
    );
    provider = BookmarkProvider(youtubeApi: YouTubeApi(dio: dio))
      ..loadInitialSnapshot(
        collections: [
          playlist,
          playlist.copyWith(id: 'b', title: 'B', order: 1, externalId: 'PL_B'),
        ],
        items: [video],
      );
  });

  Future<void> save() => provider.saveAndSync(yt, user: user);
  void edit(String url, {String destination = 'a'}) => provider.updateItem(
    itemId: 'v',
    collectionId: destination,
    title: 'Video',
    url: url,
  );
  void add(String collection, String url) => provider.addItem(
    section: yt,
    collectionId: collection,
    title: 'New',
    url: url,
  );
  List<String> requests() => [
    for (final r in calls) '${r.method} ${r.uri.pathSegments.last}',
  ];

  test('a failed second insert retries only the missing video in the confirmed playlist', () async {
    final created = provider.createCollection(section: yt, title: 'New');
    add(created.id, video.url);
    add(created.id, replacement);
    failures[3] = 403;
    await expectLater(save(), throwsA(isA<DioException>()));
    expect(provider.syncErrorFor(yt), contains('already on YouTube'));
    expect(provider.syncErrorFor(BookmarkSection.chrome), isNull);
    final diff = provider.diffFor(yt);
    expect(diff.addedCollections, isEmpty);
    expect(diff.addedItems.single.url, replacement);
    expect(provider.workingCollections.last.externalId, 'remote1');
    expect(provider.workingItems[1].externalId, 'remote2');
    await save();
    expect(requests(), [
      'POST playlists',
      'POST playlistItems',
      'POST playlistItems',
      'POST playlistItems',
    ]);
    expect(calls.last.data['snippet']['playlistId'], 'remote1');
    expect(provider.committedItems.last.externalId, 'remote4');
    expect(provider.hasAnyPendingChanges, isFalse);
  });

  for (final dest in ['a', 'b']) {
    test(
      'replacement in $dest retries only the old entry deletion after an insert',
      () async {
        edit(replacement, destination: dest);
        failures[2] = 403;
        await expectLater(save(), throwsA(isA<DioException>()));
        expect(provider.diffFor(yt).deletedItems.single.externalId, 'entry');
        expect(provider.workingItems.single.externalId, 'remote1');
        expect(provider.committedItems, hasLength(2));
        expect(
          calls.first.data['snippet']['playlistId'],
          dest == 'a' ? 'PL_A' : 'PL_B',
        );
        expect(
          calls.first.data['snippet']['resourceId']['videoId'],
          '984RYn8d4_M',
        );
        await save();
        expect(requests(), [
          'POST playlistItems',
          'DELETE playlistItems',
          'DELETE playlistItems',
        ]);
        expect(calls.last.queryParameters['id'], 'entry');
        expect(provider.committedItems.single.externalId, 'remote1');
        expect(provider.committedItems.single.url, replacement);
        expect(
          provider.committedItems.single.thumbnailUrl,
          contains('984RYn8d4_M'),
        );
        expect(provider.committedItems.single.durationSeconds, isNull);
        expect(provider.committedItems.single.publishedAt, isNull);
        expect(provider.hasAnyPendingChanges, isFalse);
      },
    );
  }

  test(
    'an insert rejection leaves the old video intact and can be cancelled',
    () async {
      edit(replacement);
      failures[1] = 400;
      await expectLater(save(), throwsA(isA<DioException>()));
      expect(requests(), ['POST playlistItems']);
      provider.cancelChanges(yt);
      expect(provider.workingItems.single, video);
    },
  );

  test(
    'same video at another URL keeps its entry ID without a write',
    () async {
      edit('https://youtu.be/1xipg02Wu8s?t=12');
      await save();
      expect(calls, isEmpty);
      expect(provider.committedItems.single.externalId, 'entry');
      expect(provider.hasAnyPendingChanges, isFalse);
    },
  );

  test('invalid replacement fails before unrelated writes', () async {
    provider.createCollection(section: yt, title: 'Other');
    edit('https://example.com/watch?v=1xipg02Wu8s');
    await expectLater(save(), throwsFormatException);
    expect(calls, isEmpty);
    expect(provider.committedItems.single, video);
  });

  test(
    'a missing response ID blocks replay until a successful reload',
    () async {
      omitId = true;
      provider.createCollection(section: yt, title: 'Unknown');
      await expectLater(save(), throwsFormatException);
      await expectLater(save(), throwsFormatException);
      expect(requests(), ['POST playlists']);
      omitId = false;
      await provider.reloadFromSource(section: yt, user: user);
      provider.createCollection(section: yt, title: 'After reload');
      await save();
      expect(requests(), ['POST playlists', 'GET playlists', 'POST playlists']);
    },
  );

  test(
    'a lost response cannot resend an insert or delete its source',
    () async {
      failures[1] = 0;
      edit(replacement);
      await expectLater(save(), throwsFormatException);
      await expectLater(save(), throwsFormatException);
      expect(requests(), ['POST playlistItems']);
      expect(provider.committedItems.single, video);
      expect(provider.hasAnyPendingChanges, isTrue);
    },
  );

  test(
    'cancel restores confirmed remote progress and preserves the other draft',
    () async {
      provider.createCollection(
        section: BookmarkSection.chrome,
        title: 'Local',
      );
      final created = provider.createCollection(section: yt, title: 'New');
      add(created.id, replacement);
      failures[2] = 403;
      await expectLater(save(), throwsA(isA<DioException>()));
      provider.cancelChanges(yt);
      expect(
        provider.workingCollections
            .singleWhere((c) => c.id == created.id)
            .externalId,
        'remote1',
      );
      expect(provider.workingItems.single, video);
      expect(provider.hasPendingChangesFor(yt), isFalse);
      expect(provider.hasPendingChangesFor(BookmarkSection.chrome), isTrue);
    },
  );

  test(
    'parallel save is rejected and a later edit stays pending with the new ID',
    () async {
      pause = Completer<void>();
      edit(replacement);
      final saving = save();
      await expectLater(save(), throwsStateError);
      edit(video.url);
      pause!.complete();
      await saving;
      expect(requests(), ['POST playlistItems', 'DELETE playlistItems']);
      expect(provider.committedItems.single.url, replacement);
      expect(
        provider.committedItems.single.thumbnailUrl,
        contains('984RYn8d4_M'),
      );
      expect(provider.committedItems.single.durationSeconds, isNull);
      expect(provider.committedItems.single.publishedAt, isNull);
      expect(provider.diffFor(yt).updatedItems.single.externalId, 'remote1');
      await save();
      expect(calls.last.queryParameters['id'], 'remote1');
      expect(provider.hasAnyPendingChanges, isFalse);
    },
  );

  test(
    'switching workspaces stops further requests and stale commits',
    () async {
      pause = Completer<void>();
      edit(replacement);
      final saving = save();
      provider.clearWorkspace();
      pause!.complete();
      await saving;
      expect(requests(), ['POST playlistItems']);
      expect(provider.committedItems, isEmpty);
      expect(provider.workingItems, isEmpty);
    },
  );
  test('confirmed rename and delete survive a later error', () async {
    provider.updateCollection(collectionId: 'a', title: 'Renamed');
    provider.deleteItems(['v']);
    add('b', replacement);
    failures[3] = 403;
    await expectLater(save(), throwsA(isA<DioException>()));
    expect(provider.committedItems, isEmpty);
    expect(provider.diffFor(yt).updatedCollections, isEmpty);
    await save();
    expect(requests(), [
      'PUT playlists',
      'DELETE playlistItems',
      'POST playlistItems',
      'POST playlistItems',
    ]);
    expect(provider.syncError, isNull);
  });

  test('retry resumes at the last confirmed order', () async {
    provider.loadInitialSnapshot(
      collections: [playlist],
      items: [
        video,
        video.copyWith(id: 'v2', externalId: 'second', order: 1),
        video.copyWith(id: 'v3', externalId: 'third', order: 2),
      ],
    );
    provider.selectCollection(yt, 'a');
    provider.reorderItems(yt, 2, 0);
    failures[2] = 403;
    await expectLater(save(), throwsA(isA<DioException>()));
    expect(provider.committedItems.map((item) => item.id), ['v', 'v3', 'v2']);
    await save();
    expect(calls.map((r) => r.data['id']), ['second', 'entry', 'entry']);
    expect(provider.hasAnyPendingChanges, isFalse);
  });

  test('retry accepts a deletion that was already applied', () async {
    edit(replacement);
    failures[2] = 0;
    failures[3] = 404;
    await expectLater(save(), throwsA(isA<DioException>()));
    await save();
    expect(requests(), [
      'POST playlistItems',
      'DELETE playlistItems',
      'DELETE playlistItems',
    ]);
    expect(provider.committedItems.single.externalId, 'remote1');
    expect(provider.hasAnyPendingChanges, isFalse);
  });
}
