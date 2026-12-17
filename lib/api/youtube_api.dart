import 'package:dio/dio.dart';

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/youtube_subscription.dart';
import '../utils/app_logger.dart';
import '../utils/url_utils.dart';

class YouTubeAccountStatus {
  const YouTubeAccountStatus({
    required this.hasYouTube,
    this.channelTitle,
    this.likesPlaylistId,
    this.diagnosticMessage,
  });

  final bool hasYouTube;
  final String? channelTitle;
  final String? likesPlaylistId;
  final String? diagnosticMessage;
}

class YouTubeOEmbedMeta {
  const YouTubeOEmbedMeta({
    required this.title,
    required this.authorName,
    this.thumbnailUrl,
  });

  final String title;
  final String authorName;
  final String? thumbnailUrl;
}

class YouTubeApi {
  YouTubeApi({Dio? dio}) : _dio = dio ?? Dio();

  static const _baseUrl = 'https://www.googleapis.com/youtube/v3';

  final Dio _dio;

  Future<YouTubeAccountStatus> checkYouTubeAccount() async {
    String? channelTitle;
    String? likesPlaylistId;
    var hasChannel = false;
    final diagnostics = <String>[];

    try {
      final channelsRes = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/channels',
        queryParameters: const <String, dynamic>{
          'part': 'id,snippet,contentDetails',
          'mine': 'true',
        },
      );
      final items = channelsRes.data?['items'];
      if (items is List && items.isNotEmpty) {
        hasChannel = true;
        final first = items.first;
        if (first is Map<String, dynamic>) {
          final snippet = first['snippet'];
          if (snippet is Map<String, dynamic>) {
            channelTitle = snippet['title'] as String?;
          }
          final contentDetails = first['contentDetails'];
          if (contentDetails is Map<String, dynamic>) {
            final related = contentDetails['relatedPlaylists'];
            if (related is Map<String, dynamic>) {
              likesPlaylistId = related['likes'] as String?;
            }
          }
        }
      }
    } catch (e) {
      final detail = _formatDioError(e);
      diagnostics.add('channels: $detail');
      appLogger.w('YouTube channels check failed: $detail');
    }

    var hasPlaylists = false;
    try {
      final playlistsRes = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/playlists',
        queryParameters: const <String, dynamic>{
          'part': 'id',
          'mine': 'true',
          'maxResults': 1,
        },
      );
      final items = playlistsRes.data?['items'];
      if (items is List && items.isNotEmpty) {
        hasPlaylists = true;
      }
    } catch (e) {
      final detail = _formatDioError(e);
      diagnostics.add('playlists: $detail');
      appLogger.w('YouTube playlists check failed: $detail');
    }

    final hasYouTube = hasChannel || hasPlaylists;
    if (!hasYouTube && diagnostics.isEmpty) {
      diagnostics.add(
        'API returned 0 channels and 0 playlists for the selected Google identity.',
      );
    }

    return YouTubeAccountStatus(
      hasYouTube: hasYouTube,
      channelTitle: channelTitle,
      likesPlaylistId: likesPlaylistId,
      diagnosticMessage: hasYouTube ? null : diagnostics.join(' | '),
    );
  }

  Future<({List<BookmarkCollection> collections, List<BookmarkItem> items})>
  fetchAllPlaylistsAndItems({String? likesPlaylistId}) async {
    final playlists = await fetchMyPlaylists();
    final allItems = <BookmarkItem>[];
    for (final playlist in playlists) {
      final remoteId = playlist.externalId ?? playlist.id;
      final items = await fetchPlaylistItems(
        remotePlaylistId: remoteId,
        localCollectionId: playlist.id,
      );
      allItems.addAll(items);
    }

    if (likesPlaylistId != null &&
        likesPlaylistId.isNotEmpty &&
        playlists.every((p) => p.externalId != likesPlaylistId)) {
      try {
        final likedColId = 'yt_pl_$likesPlaylistId';
        final likedItems = await fetchPlaylistItems(
          remotePlaylistId: likesPlaylistId,
          localCollectionId: likedColId,
        );
        if (likedItems.isNotEmpty) {
          final now = DateTime.now().toUtc();
          playlists.add(
            BookmarkCollection(
              id: likedColId,
              section: BookmarkSection.youtube,
              title: 'Liked Videos',
              externalId: likesPlaylistId,
              order: playlists.length,
              createdAt: now,
              updatedAt: now,
            ),
          );
          allItems.addAll(likedItems);
        }
      } catch (e) {
        appLogger.w('YouTube liked videos fetch skipped: $e');
      }
    }

    return (collections: playlists, items: allItems);
  }

  String _formatDioError(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final err = data['error'];
        if (err is Map<String, dynamic>) {
          final msg = err['message'] as String?;
          String? reason;
          final errors = err['errors'];
          if (errors is List &&
              errors.isNotEmpty &&
              errors.first is Map<String, dynamic>) {
            reason =
                (errors.first as Map<String, dynamic>)['reason'] as String?;
          }
          final suffix = reason != null ? ' [$reason]' : '';
          return 'HTTP ${status ?? '?'}: ${msg ?? error.message}$suffix';
        }
      }
      return 'HTTP ${status ?? '?'}: ${error.message ?? error.type.name}';
    }
    return error.toString();
  }

  Future<List<BookmarkCollection>> fetchMyPlaylists() async {
    final result = <BookmarkCollection>[];
    String? pageToken;
    var order = 0;

    do {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/playlists',
        queryParameters: <String, dynamic>{
          'part': 'snippet,contentDetails',
          'mine': 'true',
          'maxResults': 50,
          'pageToken': ?pageToken,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      if (rawItems is List) {
        for (final entry in rawItems) {
          if (entry is! Map<String, dynamic>) continue;
          final playlistId = entry['id'] as String?;
          if (playlistId == null || playlistId.isEmpty) continue;
          final snippet =
              (entry['snippet'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final publishedAt =
              DateTime.tryParse((snippet['publishedAt'] as String?) ?? '') ??
              DateTime.now().toUtc();
          result.add(
            BookmarkCollection(
              id: 'yt_pl_$playlistId',
              section: BookmarkSection.youtube,
              title: (snippet['title'] as String?) ?? 'Untitled playlist',
              description: (snippet['description'] as String?) ?? '',
              externalId: playlistId,
              order: order++,
              createdAt: publishedAt,
              updatedAt: publishedAt,
            ),
          );
        }
      }
      pageToken = data['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    return result;
  }

  Future<List<BookmarkItem>> fetchPlaylistItems({
    required String remotePlaylistId,
    required String localCollectionId,
  }) async {
    final result = <BookmarkItem>[];
    String? pageToken;

    do {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/playlistItems',
        queryParameters: <String, dynamic>{
          'part': 'snippet,contentDetails',
          'playlistId': remotePlaylistId,
          'maxResults': 50,
          'pageToken': ?pageToken,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final rawItems = data['items'];
      if (rawItems is List) {
        for (final entry in rawItems) {
          if (entry is! Map<String, dynamic>) continue;
          final playlistItemId = entry['id'] as String?;
          final snippet =
              (entry['snippet'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final contentDetails =
              (entry['contentDetails'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final resourceId =
              (snippet['resourceId'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final videoId =
              (contentDetails['videoId'] as String?) ??
              (resourceId['videoId'] as String?);
          if (videoId == null || videoId.isEmpty) continue;

          final addedAt =
              DateTime.tryParse((snippet['publishedAt'] as String?) ?? '') ??
              DateTime.now().toUtc();
          final publishedAt = DateTime.tryParse(
            (contentDetails['videoPublishedAt'] as String?) ?? '',
          );
          final channelTitle =
              (snippet['videoOwnerChannelTitle'] as String?) ??
              (snippet['channelTitle'] as String?) ??
              'YouTube';
          final thumbs = snippet['thumbnails'] as Map<String, dynamic>?;
          final thumbUrl =
              (thumbs?['medium'] as Map<String, dynamic>?)?['url'] as String? ??
              (thumbs?['default'] as Map<String, dynamic>?)?['url']
                  as String? ??
              UrlUtils.youtubeThumbnailUrl(videoId);
          final position =
              (snippet['position'] as num?)?.toInt() ?? result.length;

          result.add(
            BookmarkItem(
              id: 'yt_item_${playlistItemId ?? '${remotePlaylistId}_$videoId'}',
              section: BookmarkSection.youtube,
              collectionId: localCollectionId,
              title: (snippet['title'] as String?) ?? videoId,
              url: UrlUtils.youtubeWatchUrl(videoId),
              subtitle: channelTitle,
              thumbnailUrl: thumbUrl,
              notes: (snippet['description'] as String?) ?? '',
              order: position,
              addedAt: addedAt,
              updatedAt: addedAt,
              publishedAt: publishedAt,
              externalId: playlistItemId,
            ),
          );
        }
      }
      pageToken = data['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    result.sort((a, b) => a.order.compareTo(b.order));
    return result;
  }

  Future<String> createPlaylist({
    required String title,
    String description = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/playlists',
      queryParameters: const <String, dynamic>{'part': 'snippet,status'},
      data: <String, dynamic>{
        'snippet': <String, dynamic>{
          'title': title,
          'description': description,
        },
        'status': const <String, dynamic>{'privacyStatus': 'private'},
      },
    );
    final id = response.data?['id'] as String?;
    if (id == null || id.isEmpty) {
      throw StateError('YouTube API did not return created playlist id.');
    }
    return id;
  }

  Future<void> updatePlaylist({
    required String playlistId,
    required String title,
    String description = '',
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '$_baseUrl/playlists',
      queryParameters: const <String, dynamic>{'part': 'snippet'},
      data: <String, dynamic>{
        'id': playlistId,
        'snippet': <String, dynamic>{
          'title': title,
          'description': description,
        },
      },
    );
  }

  Future<void> deletePlaylist(String playlistId) async {
    await _dio.delete<void>(
      '$_baseUrl/playlists',
      queryParameters: <String, dynamic>{'id': playlistId},
    );
  }

  Future<String> addVideoToPlaylist({
    required String playlistId,
    required String videoId,
    int? position,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/playlistItems',
      queryParameters: const <String, dynamic>{'part': 'snippet'},
      data: <String, dynamic>{
        'snippet': <String, dynamic>{
          'playlistId': playlistId,
          'position': ?position,
          'resourceId': <String, dynamic>{
            'kind': 'youtube#video',
            'videoId': videoId,
          },
        },
      },
    );
    final id = response.data?['id'] as String?;
    if (id == null || id.isEmpty) {
      throw StateError('YouTube API did not return created playlistItem id.');
    }
    return id;
  }

  Future<void> updatePlaylistItemPosition({
    required String playlistItemId,
    required String playlistId,
    required String videoId,
    required int position,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '$_baseUrl/playlistItems',
      queryParameters: const <String, dynamic>{'part': 'snippet'},
      data: <String, dynamic>{
        'id': playlistItemId,
        'snippet': <String, dynamic>{
          'playlistId': playlistId,
          'position': position,
          'resourceId': <String, dynamic>{
            'kind': 'youtube#video',
            'videoId': videoId,
          },
        },
      },
    );
  }

  Future<void> deletePlaylistItem(String playlistItemId) async {
    await _dio.delete<void>(
      '$_baseUrl/playlistItems',
      queryParameters: <String, dynamic>{'id': playlistItemId},
    );
  }

  Future<List<YouTubeSubscription>> fetchSubscriptionsWithLastUpload({
    void Function(int checked, int total)? onProgress,
  }) async {
    final rawSubs = <YouTubeSubscription>[];
    String? pageToken;

    do {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/subscriptions',
        queryParameters: <String, dynamic>{
          'part': 'id,snippet',
          'mine': 'true',
          'maxResults': 50,
          'pageToken': ?pageToken,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final items = data['items'];
      if (items is List) {
        for (final entry in items) {
          if (entry is! Map<String, dynamic>) continue;
          final subId = entry['id'] as String?;
          final snippet =
              (entry['snippet'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final resourceId =
              (snippet['resourceId'] as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          final channelId = resourceId['channelId'] as String?;
          if (subId == null ||
              subId.isEmpty ||
              channelId == null ||
              channelId.isEmpty) {
            continue;
          }
          final thumbs = snippet['thumbnails'] as Map<String, dynamic>?;
          final thumbUrl =
              (thumbs?['default'] as Map<String, dynamic>?)?['url']
                  as String? ??
              (thumbs?['medium'] as Map<String, dynamic>?)?['url'] as String?;
          final publishedAt = DateTime.tryParse(
            (snippet['publishedAt'] as String?) ?? '',
          );

          rawSubs.add(
            YouTubeSubscription(
              subscriptionId: subId,
              channelId: channelId,
              channelTitle: (snippet['title'] as String?) ?? channelId,
              thumbnailUrl: thumbUrl,
              subscribedAt: publishedAt?.toUtc(),
            ),
          );
        }
      }
      pageToken = data['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    if (rawSubs.isEmpty) {
      onProgress?.call(0, 0);
      return rawSubs;
    }

    // Batch channels.list (50 IDs per request) to get uploads playlist IDs + video counts.
    final uploadsPlaylistByChannel = <String, String>{};
    final videoCountByChannel = <String, int>{};
    final uniqueChannelIds = rawSubs.map((s) => s.channelId).toSet().toList();
    for (var i = 0; i < uniqueChannelIds.length; i += 50) {
      final batch = uniqueChannelIds.sublist(
        i,
        i + 50 > uniqueChannelIds.length ? uniqueChannelIds.length : i + 50,
      );
      final channelsRes = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/channels',
        queryParameters: <String, dynamic>{
          'part': 'contentDetails,statistics',
          'id': batch.join(','),
          'maxResults': 50,
        },
      );
      final channelItems = channelsRes.data?['items'];
      if (channelItems is List) {
        for (final entry in channelItems) {
          if (entry is! Map<String, dynamic>) continue;
          final cid = entry['id'] as String?;
          if (cid == null || cid.isEmpty) continue;
          final contentDetails =
              entry['contentDetails'] as Map<String, dynamic>?;
          final related =
              contentDetails?['relatedPlaylists'] as Map<String, dynamic>?;
          final uploadsId = related?['uploads'] as String?;
          if (uploadsId != null && uploadsId.isNotEmpty) {
            uploadsPlaylistByChannel[cid] = uploadsId;
          }
          final stats = entry['statistics'] as Map<String, dynamic>?;
          final countStr = stats?['videoCount']?.toString();
          final count = countStr != null ? int.tryParse(countStr) : null;
          if (count != null) {
            videoCountByChannel[cid] = count;
          }
        }
      }
    }

    final total = rawSubs.length;
    var checked = 0;
    onProgress?.call(0, total);

    final results = List<YouTubeSubscription>.from(rawSubs);
    const batchSize = 6;
    for (var start = 0; start < rawSubs.length; start += batchSize) {
      final end = start + batchSize > rawSubs.length
          ? rawSubs.length
          : start + batchSize;
      await Future.wait(<Future<void>>[
        for (var idx = start; idx < end; idx++)
          () async {
            final sub = rawSubs[idx];
            final videoCount = videoCountByChannel[sub.channelId];
            final uploadsId = uploadsPlaylistByChannel[sub.channelId];
            DateTime? lastUploadAt;
            String? lastVideoTitle;

            if (uploadsId != null && (videoCount == null || videoCount > 0)) {
              try {
                final plRes = await _dio.get<Map<String, dynamic>>(
                  '$_baseUrl/playlistItems',
                  queryParameters: <String, dynamic>{
                    'part': 'snippet,contentDetails',
                    'playlistId': uploadsId,
                    'maxResults': 1,
                  },
                );
                final plItems = plRes.data?['items'];
                if (plItems is List && plItems.isNotEmpty) {
                  final first = plItems.first;
                  if (first is Map<String, dynamic>) {
                    final snippet = first['snippet'] as Map<String, dynamic>?;
                    final contentDetails =
                        first['contentDetails'] as Map<String, dynamic>?;
                    lastVideoTitle = snippet?['title'] as String?;
                    final dateStr =
                        (contentDetails?['videoPublishedAt'] as String?) ??
                        (snippet?['publishedAt'] as String?);
                    if (dateStr != null) {
                      lastUploadAt = DateTime.tryParse(dateStr)?.toUtc();
                    }
                  }
                }
              } catch (e) {
                // Empty / private / deleted uploads playlist returns 404; treat as no uploads.
                appLogger.w(
                  'Uploads check skipped for ${sub.channelTitle}: $e',
                );
              }
            }

            results[idx] = sub.copyWith(
              lastUploadAt: lastUploadAt,
              lastVideoTitle: lastVideoTitle,
              videoCount: videoCount,
            );
            checked++;
            onProgress?.call(checked, total);
          }(),
      ]);
    }

    return results;
  }

  Future<void> deleteSubscription(String subscriptionId) async {
    await _dio.delete<void>(
      '$_baseUrl/subscriptions',
      queryParameters: <String, dynamic>{'id': subscriptionId},
    );
  }

  Future<YouTubeOEmbedMeta?> fetchOEmbedMeta(String videoUrl) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://www.youtube.com/oembed',
        queryParameters: <String, dynamic>{'url': videoUrl, 'format': 'json'},
      );
      final data = response.data;
      if (data == null) return null;
      return YouTubeOEmbedMeta(
        title: (data['title'] as String?) ?? '',
        authorName: (data['author_name'] as String?) ?? '',
        thumbnailUrl: data['thumbnail_url'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
