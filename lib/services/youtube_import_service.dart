import 'dart:convert';

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../utils/url_utils.dart';

class YouTubeImportService {
  const YouTubeImportService();

  static const String jsonFormatId = 'bookmark_manager_youtube_v1';

  String exportYouTubeJson({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
  }) {
    final ytCollections =
        collections.where((c) => c.section == BookmarkSection.youtube).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final colOrderById = <String, int>{
      for (var i = 0; i < ytCollections.length; i++) ytCollections[i].id: i,
    };
    final ytItems =
        items.where((i) => i.section == BookmarkSection.youtube).toList()
          ..sort((a, b) {
            final colCmp = (colOrderById[a.collectionId] ?? 0).compareTo(
              colOrderById[b.collectionId] ?? 0,
            );
            return colCmp != 0 ? colCmp : a.order.compareTo(b.order);
          });

    final payload = <String, dynamic>{
      'format': jsonFormatId,
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'collections': ytCollections.map((c) => c.toMap()).toList(),
      'items': ytItems.map((i) => i.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  ({List<BookmarkCollection> collections, List<BookmarkItem> items})
  parseYouTubeJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid YouTube JSON backup object.');
    }
    final rawCols = decoded['collections'];
    final rawItems = decoded['items'];
    if (rawCols is! List || rawItems is! List) {
      throw const FormatException(
        'YouTube JSON backup must contain collections and items lists.',
      );
    }

    final collections = <BookmarkCollection>[];
    final validColIds = <String>{};
    for (final entry in rawCols) {
      if (entry is! Map<String, dynamic>) continue;
      final parsed = BookmarkCollection.fromMap(entry);
      if (parsed.id.isEmpty || parsed.title.trim().isEmpty) continue;
      final col = parsed.copyWith(
        section: BookmarkSection.youtube,
        clearParentId: true,
        clearExternalId: true,
      );
      collections.add(col);
      validColIds.add(col.id);
    }

    final items = <BookmarkItem>[];
    for (final entry in rawItems) {
      if (entry is! Map<String, dynamic>) continue;
      final parsed = BookmarkItem.fromMap(entry);
      if (parsed.url.trim().isEmpty) continue;
      final targetColId = validColIds.contains(parsed.collectionId)
          ? parsed.collectionId
          : (collections.isNotEmpty ? collections.first.id : '');
      if (targetColId.isEmpty) continue;

      final videoId = UrlUtils.extractYouTubeVideoId(parsed.url);
      final normalizedUrl = videoId != null
          ? UrlUtils.youtubeWatchUrl(videoId)
          : UrlUtils.normalizeUrl(parsed.url);
      items.add(
        parsed.copyWith(
          section: BookmarkSection.youtube,
          collectionId: targetColId,
          url: normalizedUrl,
          thumbnailUrl:
              parsed.thumbnailUrl ??
              (videoId != null ? UrlUtils.youtubeThumbnailUrl(videoId) : null),
          clearExternalId: true,
        ),
      );
    }

    return (collections: collections, items: items);
  }

  String exportTakeoutCsv({
    required List<BookmarkCollection> collections,
    required List<BookmarkItem> items,
  }) {
    final ytCollections =
        collections.where((c) => c.section == BookmarkSection.youtube).toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    final colOrderById = <String, int>{
      for (var i = 0; i < ytCollections.length; i++) ytCollections[i].id: i,
    };
    final colTitleById = <String, String>{
      for (final col in ytCollections) col.id: col.title,
    };

    final ytItems =
        items.where((i) => i.section == BookmarkSection.youtube).toList()
          ..sort((a, b) {
            final colCmp = (colOrderById[a.collectionId] ?? 0).compareTo(
              colOrderById[b.collectionId] ?? 0,
            );
            return colCmp != 0 ? colCmp : a.order.compareTo(b.order);
          });

    final buffer = StringBuffer();
    buffer.writeln(
      'Video ID,Playlist Video Creation Timestamp,Title,URL,Channel,Playlist',
    );
    for (final item in ytItems) {
      final videoId = UrlUtils.extractYouTubeVideoId(item.url) ?? '';
      final fields = <String>[
        videoId,
        item.addedAt.toUtc().toIso8601String(),
        item.title,
        item.url,
        item.subtitle,
        colTitleById[item.collectionId] ?? '',
      ];
      buffer.writeln(fields.map(_escapeCsv).join(','));
    }
    return buffer.toString();
  }

  ({BookmarkCollection collection, List<BookmarkItem> items}) parseTakeoutCsv(
    String csvText, {
    required String playlistTitle,
  }) {
    final multi = parseTakeoutCsvMulti(
      csvText,
      fallbackPlaylistTitle: playlistTitle,
    );
    if (multi.collections.isNotEmpty) {
      return (collection: multi.collections.first, items: multi.items);
    }

    final now = DateTime.now().toUtc();
    return (
      collection: BookmarkCollection(
        id: 'yt_csv_${now.microsecondsSinceEpoch}',
        section: BookmarkSection.youtube,
        title: playlistTitle.trim().isEmpty
            ? 'Imported Playlist'
            : playlistTitle.trim(),
        order: 0,
        createdAt: now,
        updatedAt: now,
      ),
      items: const <BookmarkItem>[],
    );
  }

  ({List<BookmarkCollection> collections, List<BookmarkItem> items})
  parseTakeoutCsvMulti(
    String csvText, {
    required String fallbackPlaylistTitle,
  }) {
    final rows = _parseCsvRows(csvText)
        .where((row) => row.any((cell) => cell.trim().isNotEmpty))
        .toList();
    final fallbackTitle = fallbackPlaylistTitle.trim().isEmpty
        ? 'Imported Playlist'
        : fallbackPlaylistTitle.trim();
    if (rows.isEmpty) {
      return (
        collections: const <BookmarkCollection>[],
        items: const <BookmarkItem>[],
      );
    }

    var startIndex = 0;
    var videoIdCol = 0;
    var timestampCol = 1;
    var titleCol = -1;
    var urlCol = -1;
    var channelCol = -1;
    var playlistCol = -1;

    final headerFields = rows.first.map((s) => s.toLowerCase().trim()).toList();
    if (headerFields.any(
      (h) => h.contains('video') || h == 'url' || h == 'playlist',
    )) {
      startIndex = 1;
      for (var i = 0; i < headerFields.length; i++) {
        final col = headerFields[i];
        if (col.contains('video id') || col == 'videoid') {
          videoIdCol = i;
        } else if (col.contains('timestamp') || col.contains('time')) {
          timestampCol = i;
        } else if (col == 'title' || col.contains('video title')) {
          titleCol = i;
        } else if (col == 'url' || col == 'link') {
          urlCol = i;
        } else if (col == 'channel' || col == 'subtitle') {
          channelCol = i;
        } else if (col == 'playlist' || col == 'collection') {
          playlistCol = i;
        }
      }
    }

    final now = DateTime.now().toUtc();
    final collectionsByTitleKey = <String, BookmarkCollection>{};
    final itemsPerCollection = <String, int>{};
    final collections = <BookmarkCollection>[];
    final items = <BookmarkItem>[];

    BookmarkCollection ensureCollection(String title) {
      final key = title.toLowerCase();
      final existing = collectionsByTitleKey[key];
      if (existing != null) return existing;
      final created = BookmarkCollection(
        id: 'yt_csv_${now.microsecondsSinceEpoch}_${collections.length}',
        section: BookmarkSection.youtube,
        title: title,
        order: collections.length,
        createdAt: now,
        updatedAt: now,
      );
      collectionsByTitleKey[key] = created;
      collections.add(created);
      return created;
    }

    String? cellAt(List<String> cells, int index) {
      if (index < 0 || index >= cells.length) return null;
      return cells[index].trim();
    }

    for (var i = startIndex; i < rows.length; i++) {
      final cells = rows[i];
      final rawVideo = cellAt(cells, videoIdCol) ?? '';
      final rawUrl = cellAt(cells, urlCol) ?? '';
      final videoId =
          UrlUtils.extractYouTubeVideoId(rawVideo) ??
          UrlUtils.extractYouTubeVideoId(rawUrl);

      final String resolvedUrl;
      if (videoId != null) {
        resolvedUrl = UrlUtils.youtubeWatchUrl(videoId);
      } else if (rawUrl.isNotEmpty &&
          UrlUtils.isValidHttpUrl(UrlUtils.normalizeUrl(rawUrl))) {
        resolvedUrl = UrlUtils.normalizeUrl(rawUrl);
      } else {
        continue;
      }

      final playlistName = cellAt(cells, playlistCol);
      final targetCol = ensureCollection(
        (playlistName != null && playlistName.isNotEmpty)
            ? playlistName
            : fallbackTitle,
      );

      final tsStr = cellAt(cells, timestampCol);
      final addedAt = (tsStr != null && tsStr.isNotEmpty)
          ? (DateTime.tryParse(tsStr) ?? now)
          : now;
      final rawTitle = cellAt(cells, titleCol);
      final title = (rawTitle != null && rawTitle.isNotEmpty)
          ? rawTitle
          : (videoId != null ? 'YouTube ($videoId)' : resolvedUrl);
      final rawChannel = cellAt(cells, channelCol);
      final subtitle = (rawChannel != null && rawChannel.isNotEmpty)
          ? rawChannel
          : 'YouTube';
      final order = itemsPerCollection[targetCol.id] ?? 0;
      itemsPerCollection[targetCol.id] = order + 1;

      items.add(
        BookmarkItem(
          id: 'yt_csv_item_${now.microsecondsSinceEpoch}_$i',
          section: BookmarkSection.youtube,
          collectionId: targetCol.id,
          title: title,
          url: resolvedUrl,
          subtitle: subtitle,
          thumbnailUrl: videoId != null
              ? UrlUtils.youtubeThumbnailUrl(videoId)
              : null,
          order: order,
          addedAt: addedAt.toUtc(),
          updatedAt: addedAt.toUtc(),
        ),
      );
    }

    return (collections: collections, items: items);
  }

  List<BookmarkItem> parseUrlLines(
    String rawText, {
    required String collectionId,
  }) {
    final lines = const LineSplitter().convert(rawText);
    final now = DateTime.now().toUtc();
    final items = <BookmarkItem>[];

    for (var i = 0; i < lines.length; i++) {
      final trimmed = lines[i].trim();
      if (trimmed.isEmpty) continue;

      String? customTitle;
      var rawUrl = trimmed;
      final pipeIndex = trimmed.indexOf('|');
      if (pipeIndex > 0 && pipeIndex < trimmed.length - 1) {
        customTitle = trimmed.substring(0, pipeIndex).trim();
        rawUrl = trimmed.substring(pipeIndex + 1).trim();
      }

      final videoId = UrlUtils.extractYouTubeVideoId(rawUrl);
      final normalizedUrl = videoId != null
          ? UrlUtils.youtubeWatchUrl(videoId)
          : UrlUtils.normalizeUrl(rawUrl);
      if (!UrlUtils.isValidHttpUrl(normalizedUrl)) continue;

      items.add(
        BookmarkItem(
          id: 'yt_line_${now.microsecondsSinceEpoch}_$i',
          section: BookmarkSection.youtube,
          collectionId: collectionId,
          title: (customTitle != null && customTitle.isNotEmpty)
              ? customTitle
              : (videoId != null ? 'YouTube ($videoId)' : normalizedUrl),
          url: normalizedUrl,
          subtitle: 'YouTube',
          thumbnailUrl: videoId != null
              ? UrlUtils.youtubeThumbnailUrl(videoId)
              : null,
          order: items.length,
          addedAt: now,
          updatedAt: now,
        ),
      );
    }

    return items;
  }

  String _escapeCsv(String value) {
    if (!value.contains(',') &&
        !value.contains('"') &&
        !value.contains('\n') &&
        !value.contains('\r')) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }

  List<List<String>> _parseCsvRows(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          cell.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          row.add(cell.toString());
          cell.clear();
        } else if (ch == '\r' || ch == '\n') {
          if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
            i++;
          }
          row.add(cell.toString());
          cell.clear();
          rows.add(row);
          row = <String>[];
        } else {
          cell.write(ch);
        }
      }
    }

    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      rows.add(row);
    }
    return rows;
  }
}
