import 'package:bookmark_manager/api/youtube_api.dart';
import 'package:bookmark_manager/models/youtube_subscription.dart';
import 'package:bookmark_manager/providers/bookmark_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'YouTubeSubscription.isInactiveBefore handles cutoffs and null uploads',
    () {
      final now = DateTime.utc(2026, 12, 17);
      final oneYearAgo = YouTubeSubscription.cutoffForMonths(12, now: now);
      final sixMonthsAgo = YouTubeSubscription.cutoffForMonths(6, now: now);

      final activeRecent = YouTubeSubscription(
        subscriptionId: 's1',
        channelId: 'c1',
        channelTitle: 'Active',
        lastUploadAt: DateTime.utc(2026, 10, 1),
      );
      final eightMonthsInactive = YouTubeSubscription(
        subscriptionId: 's2',
        channelId: 'c2',
        channelTitle: 'EightMonths',
        lastUploadAt: DateTime.utc(2026, 4, 1),
      );
      final eighteenMonthsInactive = YouTubeSubscription(
        subscriptionId: 's3',
        channelId: 'c3',
        channelTitle: 'EighteenMonths',
        lastUploadAt: DateTime.utc(2025, 6, 1),
      );
      const noUploads = YouTubeSubscription(
        subscriptionId: 's4',
        channelId: 'c4',
        channelTitle: 'NoUploads',
      );

      expect(activeRecent.isInactiveBefore(oneYearAgo), isFalse);
      expect(activeRecent.isInactiveBefore(sixMonthsAgo), isFalse);

      expect(eightMonthsInactive.isInactiveBefore(oneYearAgo), isFalse);
      expect(eightMonthsInactive.isInactiveBefore(sixMonthsAgo), isTrue);

      expect(eighteenMonthsInactive.isInactiveBefore(oneYearAgo), isTrue);
      expect(noUploads.isInactiveBefore(oneYearAgo), isFalse);
      expect(
        noUploads.copyWith(videoCount: 12).isInactiveBefore(oneYearAgo),
        isFalse,
      );
      expect(
        noUploads.copyWith(videoCount: 0).isInactiveBefore(oneYearAgo),
        isTrue,
      );
      expect(noUploads.channelUrl, 'https://www.youtube.com/channel/c4');
    },
  );

  test(
    'YouTubeApi fetches subscriptions with uploads and unsubscribes',
    () async {
      final calls = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls.add('${options.method} ${options.path}');
            if (options.path.endsWith('/subscriptions') &&
                options.method == 'GET') {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'items': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 'sub_old',
                        'snippet': <String, dynamic>{
                          'title': 'Old Channel',
                          'publishedAt': '2024-01-01T00:00:00Z',
                          'resourceId': <String, dynamic>{
                            'channelId': 'UC_OLD',
                          },
                        },
                      },
                      <String, dynamic>{
                        'id': 'sub_empty',
                        'snippet': <String, dynamic>{
                          'title': 'Empty Channel',
                          'publishedAt': '2024-02-01T00:00:00Z',
                          'resourceId': <String, dynamic>{
                            'channelId': 'UC_EMPTY',
                          },
                        },
                      },
                    ],
                  },
                ),
              );
              return;
            }
            if (options.path.endsWith('/channels')) {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'items': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 'UC_OLD',
                        'contentDetails': <String, dynamic>{
                          'relatedPlaylists': <String, dynamic>{
                            'uploads': 'UU_OLD',
                          },
                        },
                        'statistics': <String, dynamic>{'videoCount': '12'},
                      },
                      <String, dynamic>{
                        'id': 'UC_EMPTY',
                        'contentDetails': <String, dynamic>{
                          'relatedPlaylists': <String, dynamic>{
                            'uploads': 'UU_EMPTY',
                          },
                        },
                        'statistics': <String, dynamic>{'videoCount': '0'},
                      },
                    ],
                  },
                ),
              );
              return;
            }
            if (options.path.endsWith('/playlistItems')) {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'items': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'snippet': <String, dynamic>{
                          'title': 'Final Episode',
                          'publishedAt': '2024-05-10T10:00:00Z',
                        },
                        'contentDetails': <String, dynamic>{
                          'videoPublishedAt': '2024-05-10T10:00:00Z',
                        },
                      },
                    ],
                  },
                ),
              );
              return;
            }
            if (options.path.endsWith('/subscriptions') &&
                options.method == 'DELETE') {
              handler.resolve(
                Response<void>(requestOptions: options, statusCode: 204),
              );
              return;
            }
            handler.reject(DioException(requestOptions: options));
          },
        ),
      );

      final api = YouTubeApi(dio: dio);
      final subs = await api.fetchSubscriptionsWithLastUpload();
      expect(subs.length, 2);
      expect(subs[0].channelTitle, 'Old Channel');
      expect(subs[0].lastVideoTitle, 'Final Episode');
      expect(subs[0].lastUploadAt, DateTime.utc(2024, 5, 10, 10));
      expect(subs[1].channelTitle, 'Empty Channel');
      expect(subs[1].lastUploadAt, isNull);
      expect(subs[1].videoCount, 0);

      await api.deleteSubscription('sub_old');
      expect(
        calls.any(
          (c) => c.startsWith('DELETE ') && c.endsWith('/subscriptions'),
        ),
        isTrue,
      );
    },
  );

  test('BookmarkProvider loads and unsubscribes demo subscriptions', () async {
    final provider = BookmarkProvider(youtubeApi: YouTubeApi());
    final initial = await provider.loadYouTubeSubscriptions(isDemo: true);
    expect(initial.length, 5);

    final cutoff1y = YouTubeSubscription.cutoffForMonths(12);
    final inactive1y = initial
        .where((s) => s.isInactiveBefore(cutoff1y))
        .toList();
    expect(inactive1y.length, 3);

    final res = await provider.unsubscribeYouTubeChannels(
      isDemo: true,
      subscriptions: inactive1y,
    );
    expect(res.removed, 3);
    expect(res.errors, isEmpty);

    final after = await provider.loadYouTubeSubscriptions(isDemo: true);
    expect(after.length, 2);
  });

  test(
    'YouTubeApi fetches playlists and Liked Videos in parallel, skips empty playlists, and reports video-weighted progress',
    () async {
      final requestedPlaylistIds = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.endsWith('/playlists')) {
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'items': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'id': 'PL_EMPTY',
                        'snippet': <String, dynamic>{
                          'title': 'Empty List',
                          'publishedAt': '2026-01-01T00:00:00Z',
                        },
                        'contentDetails': <String, dynamic>{'itemCount': 0},
                      },
                      <String, dynamic>{
                        'id': 'PL_ONE',
                        'snippet': <String, dynamic>{
                          'title': 'First List',
                          'publishedAt': '2026-01-02T00:00:00Z',
                        },
                        'contentDetails': <String, dynamic>{'itemCount': 2},
                      },
                    ],
                  },
                ),
              );
              return;
            }
            if (options.path.endsWith('/playlistItems')) {
              final pid = options.queryParameters['playlistId'] as String?;
              final pageToken = options.queryParameters['pageToken'] as String?;
              if (pid != null) requestedPlaylistIds.add(pid);

              if (pid == 'PL_ONE') {
                handler.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, dynamic>{
                      'pageInfo': <String, dynamic>{'totalResults': 2},
                      'items': <Map<String, dynamic>>[
                        <String, dynamic>{
                          'id': 'it_1',
                          'snippet': <String, dynamic>{
                            'title': 'Video 1',
                            'position': 0,
                            'publishedAt': '2026-01-03T00:00:00Z',
                            'resourceId': <String, dynamic>{'videoId': 'v1111111111'},
                          },
                        },
                        <String, dynamic>{
                          'id': 'it_2',
                          'snippet': <String, dynamic>{
                            'title': 'Video 2',
                            'position': 1,
                            'publishedAt': '2026-01-04T00:00:00Z',
                            'resourceId': <String, dynamic>{'videoId': 'v2222222222'},
                          },
                        },
                      ],
                    },
                  ),
                );
                return;
              }

              if (pid == 'LL' && pageToken == null) {
                handler.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, dynamic>{
                      'nextPageToken': 'PAGE_2',
                      'pageInfo': <String, dynamic>{'totalResults': 3},
                      'items': <Map<String, dynamic>>[
                        <String, dynamic>{
                          'id': 'lk_1',
                          'snippet': <String, dynamic>{
                            'title': 'Liked 1',
                            'position': 0,
                            'publishedAt': '2026-01-05T00:00:00Z',
                            'resourceId': <String, dynamic>{'videoId': 'l1111111111'},
                          },
                        },
                        <String, dynamic>{
                          'id': 'lk_2',
                          'snippet': <String, dynamic>{
                            'title': 'Liked 2',
                            'position': 1,
                            'publishedAt': '2026-01-06T00:00:00Z',
                            'resourceId': <String, dynamic>{'videoId': 'l2222222222'},
                          },
                        },
                      ],
                    },
                  ),
                );
                return;
              }

              if (pid == 'LL' && pageToken == 'PAGE_2') {
                handler.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, dynamic>{
                      'pageInfo': <String, dynamic>{'totalResults': 3},
                      'items': <Map<String, dynamic>>[
                        <String, dynamic>{
                          'id': 'lk_3',
                          'snippet': <String, dynamic>{
                            'title': 'Liked 3',
                            'position': 2,
                            'publishedAt': '2026-01-07T00:00:00Z',
                            'resourceId': <String, dynamic>{'videoId': 'l3333333333'},
                          },
                        },
                      ],
                    },
                  ),
                );
                return;
              }
            }
            handler.reject(DioException(requestOptions: options));
          },
        ),
      );

      final progressEvents = <({String title, int loaded, int total, int done, int totalPl})>[];
      final api = YouTubeApi(dio: dio);
      final result = await api.fetchAllPlaylistsAndItems(
        likesPlaylistId: 'LL',
        onProgress: ({
          required playlistTitle,
          required loadedVideos,
          required totalVideos,
          required completedPlaylists,
          required totalPlaylists,
        }) {
          progressEvents.add((
            title: playlistTitle,
            loaded: loadedVideos,
            total: totalVideos,
            done: completedPlaylists,
            totalPl: totalPlaylists,
          ));
        },
      );

      expect(requestedPlaylistIds, isNot(contains('PL_EMPTY')));
      expect(requestedPlaylistIds, containsAll(<String>['PL_ONE', 'LL']));
      expect(result.collections.length, 3);
      expect(result.collections.last.title, 'Liked Videos');
      expect(result.items.length, 5);

      expect(progressEvents, isNotEmpty);
      expect(progressEvents.last.loaded, 5);
      expect(progressEvents.last.total, 5);
      expect(progressEvents.last.done, 3);
      expect(progressEvents.last.totalPl, 3);
      // Intermediate events while unfinished never falsely hit 100%.
      final midEvents = progressEvents.where((e) => e.done < e.totalPl);
      expect(midEvents.every((e) => e.loaded < e.total), isTrue);
    },
  );
}
