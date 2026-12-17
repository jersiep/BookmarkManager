import 'package:flutter/foundation.dart';

import '../api/youtube_api.dart';
import '../models/auth_user.dart';
import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../utils/app_logger.dart';
import 'chrome_bookmark_parser.dart';
import 'chrome_local_reader.dart';

enum StartupStage { restoringSession, loadingYouTube, loadingChrome }

class StartupProgress {
  const StartupProgress({
    required this.stage,
    this.detail,
    this.completed,
    this.total,
    this.itemsLoaded = 0,
    this.playlistsDone,
    this.playlistsTotal,
  });

  final StartupStage stage;
  final String? detail;
  final int? completed;
  final int? total;
  final int itemsLoaded;
  final int? playlistsDone;
  final int? playlistsTotal;

  double? get fraction =>
      (completed != null && total != null && total! > 0)
          ? (completed! / total!).clamp(0.0, 1.0)
          : null;
}

({List<BookmarkCollection> collections, List<BookmarkItem> items})
_parseChromeJsonIsolate(String raw) {
  return const ChromeBookmarkParser().parseChromeJson(raw);
}

class CapabilityProbeResult {
  const CapabilityProbeResult({
    required this.user,
    required this.collections,
    required this.items,
    this.originalChromeJson,
    this.fromCache = false,
    this.loadError,
  });

  final AuthUser user;
  final List<BookmarkCollection> collections;
  final List<BookmarkItem> items;
  final String? originalChromeJson;
  final bool fromCache;
  final Object? loadError;
}

typedef _YouTubeLoadResult = ({
  bool enabled,
  Object? error,
  String? channelTitle,
  String? diagnostic,
  List<BookmarkCollection> collections,
  List<BookmarkItem> items,
});

typedef _ChromeLoadResult = ({
  bool enabled,
  bool accessDenied,
  Object? error,
  String? profilePath,
  String? profileLabel,
  String? originalJson,
  String? diagnostic,
  List<BookmarkCollection> collections,
  List<BookmarkItem> items,
});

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
  // Kept for constructor compatibility; JSON parsing runs via top-level isolate helper.
  // ignore: unused_field
  final ChromeBookmarkParser _chromeParser;

  Future<CapabilityProbeResult> probeAndLoad(
    AuthUser user, {
    void Function(StartupProgress progress)? onProgress,
  }) async {
    onProgress?.call(const StartupProgress(stage: StartupStage.loadingYouTube));

    final chromeFuture = _loadChromeProfile(user);
    final ytFuture = _loadYouTubeData(onProgress: onProgress);

    final ytResult = await ytFuture;
    onProgress?.call(
      StartupProgress(
        stage: StartupStage.loadingChrome,
        detail: user.chromeProfileLabel ?? 'Chrome',
      ),
    );
    final chromeResult = await chromeFuture;
    if (chromeResult.enabled) {
      onProgress?.call(
        StartupProgress(
          stage: StartupStage.loadingChrome,
          detail: chromeResult.profileLabel ?? 'Chrome',
          completed: 1,
          total: 1,
          itemsLoaded: chromeResult.items.length,
        ),
      );
    }

    final allCollections = <BookmarkCollection>[
      ...ytResult.collections,
      ...chromeResult.collections,
    ];
    final allItems = <BookmarkItem>[
      ...ytResult.items,
      ...chromeResult.items,
    ];

    final updatedUser = user.copyWith(
      youtubeEnabled: ytResult.enabled,
      chromeEnabled: chromeResult.enabled,
      chromeAccessDenied: chromeResult.accessDenied,
      chromeProfilePath: chromeResult.profilePath,
      chromeProfileLabel: chromeResult.profileLabel,
      chromeDiagnostic: chromeResult.diagnostic,
      clearChromeDiagnostic: chromeResult.diagnostic == null,
      youtubeChannelTitle: ytResult.channelTitle,
      youtubeDiagnostic: ytResult.diagnostic,
      clearYouTubeDiagnostic: ytResult.diagnostic == null,
      lastCheckedAt: DateTime.now().toUtc(),
    );

    return CapabilityProbeResult(
      user: updatedUser,
      collections: allCollections,
      items: allItems,
      originalChromeJson: chromeResult.originalJson,
      loadError:
          ytResult.error ??
          chromeResult.error ??
          (user.youtubeEnabled && !ytResult.enabled
              ? ytResult.diagnostic
              : null),
    );
  }

  Future<_YouTubeLoadResult> _loadYouTubeData({
    void Function(StartupProgress progress)? onProgress,
  }) async {
    Object? error;
    var youtubeEnabled = false;
    String? youtubeChannelTitle;
    String? youtubeDiagnostic;
    var collections = <BookmarkCollection>[];
    var items = <BookmarkItem>[];

    try {
      final ytStatus = await _youtubeApi.checkYouTubeAccount();
      youtubeChannelTitle = ytStatus.channelTitle;
      youtubeDiagnostic = ytStatus.diagnosticMessage;
      if (ytStatus.hasYouTube) {
        youtubeEnabled = true;
        final loaded = await _youtubeApi.fetchAllPlaylistsAndItems(
          likesPlaylistId: ytStatus.likesPlaylistId,
          onProgress:
              ({
                required playlistTitle,
                required loadedVideos,
                required totalVideos,
                required completedPlaylists,
                required totalPlaylists,
              }) {
                onProgress?.call(
                  StartupProgress(
                    stage: StartupStage.loadingYouTube,
                    detail: playlistTitle,
                    completed: loadedVideos,
                    total: totalVideos,
                    itemsLoaded: loadedVideos,
                    playlistsDone: completedPlaylists,
                    playlistsTotal: totalPlaylists,
                  ),
                );
              },
        );
        collections = loaded.collections;
        items = loaded.items;
      }
    } catch (e) {
      error = e;
      youtubeDiagnostic = e.toString();
      appLogger.w('YouTube capability check failed: $e');
    }

    return (
      error: error,
      enabled: youtubeEnabled,
      channelTitle: youtubeChannelTitle,
      diagnostic: youtubeDiagnostic,
      collections: collections,
      items: items,
    );
  }

  Future<_ChromeLoadResult> _loadChromeProfile(AuthUser user) async {
    Object? error;
    var chromeEnabled = false;
    var accessDenied = false;
    String? chromeProfilePath = user.chromeProfilePath;
    String? chromeProfileLabel = user.chromeProfileLabel;
    String? originalChromeJson;
    String? diagnostic;
    var collections = <BookmarkCollection>[];
    var items = <BookmarkItem>[];

    try {
      if (chromeProfilePath != null && chromeProfilePath.isNotEmpty) {
        final raw = await _chromeReader.readProfileFile(chromeProfilePath);
        final parsed = await compute(_parseChromeJsonIsolate, raw);
        if (parsed.items.isNotEmpty || parsed.collections.isNotEmpty) {
          chromeEnabled = true;
          originalChromeJson = raw;
          collections = parsed.collections;
          items = parsed.items;
        }
      } else {
        final discovery = await _chromeReader
            .discoverLocalChromeProfilesDetailed();
        accessDenied = discovery.accessDenied;
        diagnostic = discovery.diagnosticMessage;
        final normalizedEmail = user.email.trim().toLowerCase();
        if (normalizedEmail.isNotEmpty) {
          for (final profile in discovery.profiles) {
            if ((profile.email ?? '').trim().toLowerCase() != normalizedEmail) {
              continue;
            }
            try {
              final raw = await _chromeReader.readProfileFile(profile.path);
              final parsed = await compute(_parseChromeJsonIsolate, raw);
              if (parsed.items.isNotEmpty || parsed.collections.length > 1) {
                chromeEnabled = true;
                accessDenied = false;
                diagnostic = null;
                chromeProfilePath = profile.path;
                chromeProfileLabel = profile.label;
                originalChromeJson = raw;
                collections = parsed.collections;
                items = parsed.items;
                break;
              }
            } catch (e) {
              if (_chromeReader.isPermissionError(e)) {
                accessDenied = true;
                diagnostic ??= e.toString();
              }
              appLogger.w('Could not inspect Chrome profile ${profile.path}: $e');
            }
          }
        }
      }
    } catch (e) {
      if (_chromeReader.isPermissionError(e)) {
        accessDenied = true;
        diagnostic = e.toString();
      } else {
        error = e;
      }
      appLogger.w('Chrome profile capability check failed: $e');
    }

    return (
      error: error,
      enabled: chromeEnabled,
      accessDenied: accessDenied,
      profilePath: chromeProfilePath,
      profileLabel: chromeProfileLabel,
      originalJson: originalChromeJson,
      diagnostic: diagnostic,
      collections: collections,
      items: items,
    );
  }
}
