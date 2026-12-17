import '../api/youtube_api.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../utils/app_logger.dart';
import 'chrome_bookmark_parser.dart';
import 'chrome_local_reader.dart';

class CapabilityProbeResult {
  const CapabilityProbeResult({
    required this.user,
    required this.collections,
    required this.items,
    this.originalChromeJson,
  });

  final AuthUser user;
  final List<BookmarkCollection> collections;
  final List<BookmarkItem> items;
  final String? originalChromeJson;
}

class AccountCapabilityService {
  AccountCapabilityService({
    required YouTubeApi youtubeApi,
    ChromeLocalReader chromeReader = const ChromeLocalReader(),
    ChromeBookmarkParser chromeParser = const ChromeBookmarkParser(),
  }) : _youtubeApi = youtubeApi,
       _chromeReader = chromeReader,
       _chromeParser = chromeParser;

  final YouTubeApi _youtubeApi;
  final ChromeLocalReader _chromeReader;
  final ChromeBookmarkParser _chromeParser;

  Future<CapabilityProbeResult> probeAndLoad(AuthUser user) async {
    final allCollections = <BookmarkCollection>[];
    final allItems = <BookmarkItem>[];

    // 1. Official YouTube API check & online playlist load
    var youtubeEnabled = false;
    String? youtubeChannelTitle;
    String? youtubeDiagnostic;
    try {
      final ytStatus = await _youtubeApi.checkYouTubeAccount();
      youtubeChannelTitle = ytStatus.channelTitle;
      youtubeDiagnostic = ytStatus.diagnosticMessage;
      if (ytStatus.hasYouTube) {
        youtubeEnabled = true;
        final loaded = await _youtubeApi.fetchAllPlaylistsAndItems(
          likesPlaylistId: ytStatus.likesPlaylistId,
        );
        allCollections.addAll(loaded.collections);
        allItems.addAll(loaded.items);
      }
    } catch (e) {
      youtubeDiagnostic = e.toString();
      appLogger.w('YouTube capability check failed: $e');
    }

    // 2. Chrome local profile directory check (Firefox-style profile discovery)
    var chromeEnabled = false;
    String? chromeProfilePath = user.chromeProfilePath;
    String? chromeProfileLabel = user.chromeProfileLabel;
    String? originalChromeJson;

    try {
      if (chromeProfilePath != null && chromeProfilePath.isNotEmpty) {
        final raw = await _chromeReader.readProfileFile(chromeProfilePath);
        final parsed = _chromeParser.parseChromeJson(raw);
        if (parsed.items.isNotEmpty || parsed.collections.isNotEmpty) {
          chromeEnabled = true;
          originalChromeJson = raw;
          allCollections.addAll(parsed.collections);
          allItems.addAll(parsed.items);
        }
      } else {
        final matchedProfile = await _chromeReader.findProfileForEmail(
          user.email,
        );
        if (matchedProfile != null) {
          final raw = await _chromeReader.readProfileFile(matchedProfile.path);
          final parsed = _chromeParser.parseChromeJson(raw);
          if (parsed.items.isNotEmpty || parsed.collections.length > 1) {
            chromeEnabled = true;
            chromeProfilePath = matchedProfile.path;
            chromeProfileLabel = matchedProfile.label;
            originalChromeJson = raw;
            allCollections.addAll(parsed.collections);
            allItems.addAll(parsed.items);
          }
        }
      }
    } catch (e) {
      appLogger.w('Chrome profile capability check failed: $e');
    }

    final updatedUser = user.copyWith(
      youtubeEnabled: youtubeEnabled,
      chromeEnabled: chromeEnabled,
      chromeProfilePath: chromeProfilePath,
      chromeProfileLabel: chromeProfileLabel,
      youtubeChannelTitle: youtubeChannelTitle,
      youtubeDiagnostic: youtubeDiagnostic,
      clearYouTubeDiagnostic: youtubeDiagnostic == null,
      lastCheckedAt: DateTime.now().toUtc(),
    );

    return CapabilityProbeResult(
      user: updatedUser,
      collections: allCollections,
      items: allItems,
      originalChromeJson: originalChromeJson,
    );
  }
}
