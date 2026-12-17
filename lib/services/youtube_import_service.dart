import 'dart:convert';

import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../utils/url_utils.dart';

class YouTubeImportService {
  const YouTubeImportService();

  ({BookmarkCollection collection, List<BookmarkItem> items}) parseTakeoutCsv(
    String csvText, {
    required String playlistTitle,
  }) {
    final lines = const LineSplitter()
        .convert(csvText)
        .where((line) => line.trim().isNotEmpty)
        .toList();

    final now = DateTime.now().toUtc();
    final collectionId = 'yt_csv_${now.microsecondsSinceEpoch}';
    final collection = BookmarkCollection(
      id: collectionId,
      section: BookmarkSection.youtube,
      title: playlistTitle.trim().isEmpty
          ? 'Imported Playlist'
          : playlistTitle.trim(),
      order: 0,
      createdAt: now,
      updatedAt: now,
    );

    if (lines.isEmpty) {
      return (collection: collection, items: const <BookmarkItem>[]);
    }

    var startIndex = 0;
    var videoIdCol = 0;
    var timestampCol = 1;
    var titleCol = -1;

    final headerFields = _splitCsvLine(lines.first)
        .map((s) => s.toLowerCase().trim())
        .toList();
    if (headerFields.any((h) => h.contains('video'))) {
      startIndex = 1;
      for (var i = 0; i < headerFields.length; i++) {
        final col = headerFields[i];
        if (col.contains('video id') || col == 'videoid') {
          videoIdCol = i;
        } else if (col.contains('timestamp') || col.contains('time')) {
          timestampCol = i;
        } else if (col.contains('title')) {
          titleCol = i;
        }
      }
    }

    final items = <BookmarkItem>[];
    for (var i = startIndex; i < lines.length; i++) {
      final cells = _splitCsvLine(lines[i]);
      if (cells.length <= videoIdCol) continue;
      final rawVideo = cells[videoIdCol].trim();
      final videoId = UrlUtils.extractYouTubeVideoId(rawVideo);
      if (videoId == null) continue;

      final addedAt = (timestampCol >= 0 && timestampCol < cells.length)
          ? (DateTime.tryParse(cells[timestampCol].trim()) ?? now)
          : now;
      final title =
          (titleCol >= 0 &&
              titleCol < cells.length &&
              cells[titleCol].trim().isNotEmpty)
          ? cells[titleCol].trim()
          : 'YouTube ($videoId)';

      items.add(
        BookmarkItem(
          id: 'yt_csv_item_${now.microsecondsSinceEpoch}_$i',
          section: BookmarkSection.youtube,
          collectionId: collectionId,
          title: title,
          url: UrlUtils.youtubeWatchUrl(videoId),
          subtitle: 'YouTube',
          thumbnailUrl: UrlUtils.youtubeThumbnailUrl(videoId),
          order: items.length,
          addedAt: addedAt.toUtc(),
          updatedAt: addedAt.toUtc(),
        ),
      );
    }

    return (collection: collection, items: items);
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

  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString());
    return result;
  }
}
