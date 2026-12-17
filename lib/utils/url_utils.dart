abstract final class UrlUtils {
  static final RegExp _videoIdRegExp = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static String extractHost(String rawUrl) {
    try {
      final normalized = normalizeUrl(rawUrl);
      final uri = Uri.tryParse(normalized);
      if (uri == null || uri.host.isEmpty) {
        return rawUrl.trim();
      }
      return uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
    } catch (_) {
      return rawUrl.trim();
    }
  }

  static String? _safeQueryParam(Uri uri, String key) {
    try {
      return uri.queryParameters[key];
    } catch (_) {
      return null;
    }
  }

  static List<String> _safePathSegments(Uri uri) {
    try {
      return uri.pathSegments;
    } catch (_) {
      return const <String>[];
    }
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

  static bool _isYouTubeHost(String host) =>
      host == 'youtube.com' ||
      host.endsWith('.youtube.com') ||
      host == 'youtube-nocookie.com' ||
      host.endsWith('.youtube-nocookie.com');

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
      final segments = _safePathSegments(uri);
      final segment = segments.isNotEmpty ? segments.first : '';
      return _videoIdRegExp.hasMatch(segment) ? segment : null;
    }

    if (_isYouTubeHost(host)) {
      final vParam = _safeQueryParam(uri, 'v');
      if (vParam != null && _videoIdRegExp.hasMatch(vParam)) {
        return vParam;
      }
      final segments = _safePathSegments(uri);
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
    final listParam =
        uri != null && (_isYouTubeHost(uri.host) || uri.host == 'youtu.be')
        ? _safeQueryParam(uri, 'list')
        : null;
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
