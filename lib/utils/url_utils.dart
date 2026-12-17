abstract final class UrlUtils {
  static final RegExp _videoIdRegExp = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static String extractHost(String rawUrl) {
    final normalized = normalizeUrl(rawUrl);
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      return rawUrl.trim();
    }
    return uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
  }

  static String normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && parsed.hasScheme) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  static bool isValidHttpUrl(String raw) {
    final uri = Uri.tryParse(normalizeUrl(raw));
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static String? extractYouTubeVideoId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (_videoIdRegExp.hasMatch(trimmed)) {
      return trimmed;
    }

    final uri = Uri.tryParse(normalizeUrl(trimmed));
    if (uri == null) return null;

    final host = uri.host.toLowerCase();
    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      final segment = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
      return _videoIdRegExp.hasMatch(segment) ? segment : null;
    }

    if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && _videoIdRegExp.hasMatch(vParam)) {
        return vParam;
      }
      final segments = uri.pathSegments;
      if (segments.length >= 2) {
        final first = segments.first;
        if (first == 'shorts' || first == 'live' || first == 'embed') {
          final candidate = segments[1];
          if (_videoIdRegExp.hasMatch(candidate)) {
            return candidate;
          }
        }
      }
    }

    return null;
  }

  static String? extractYouTubePlaylistId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(normalizeUrl(trimmed));
    final listParam = uri?.queryParameters['list'];
    if (listParam != null && listParam.isNotEmpty) {
      return listParam;
    }
    if (RegExp(r'^(PL|UU|LL|WL|OLAK)[A-Za-z0-9_-]+$').hasMatch(trimmed)) {
      return trimmed;
    }
    return null;
  }

  static String youtubeWatchUrl(String videoId) =>
      'https://www.youtube.com/watch?v=$videoId';

  static String youtubeThumbnailUrl(String videoId) =>
      'https://i.ytimg.com/vi/$videoId/mqdefault.jpg';
}
