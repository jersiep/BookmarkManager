import '../models/bookmark_collection.dart';
import '../models/bookmark_item.dart';
import '../models/bookmark_section.dart';
import '../models/youtube_subscription.dart';
import '../utils/url_utils.dart';

class DemoWorkspaceService {
  const DemoWorkspaceService();

  ({List<BookmarkCollection> collections, List<BookmarkItem> items})
  buildDemoWorkspace({
    required bool includeYouTube,
    required bool includeChrome,
  }) {
    final collections = <BookmarkCollection>[];
    final items = <BookmarkItem>[];

    if (includeYouTube) {
      collections.addAll(_demoYouTubeCollections());
      items.addAll(_demoYouTubeItems());
    }
    if (includeChrome) {
      collections.addAll(_demoChromeCollections());
      items.addAll(_demoChromeItems());
    }

    return (collections: collections, items: items);
  }

  List<BookmarkCollection> _demoYouTubeCollections() {
    return <BookmarkCollection>[
      BookmarkCollection(
        id: 'demo_yt_flutter',
        section: BookmarkSection.youtube,
        title: 'Flutter & Dart Deep Dives',
        description: 'Architecture, Impeller, adaptive layouts and tooling',
        externalId: 'PL_DEMO_FLUTTER',
        order: 0,
        createdAt: DateTime.utc(2025, 9, 10),
        updatedAt: DateTime.utc(2026, 11, 20),
      ),
      BookmarkCollection(
        id: 'demo_yt_systems',
        section: BookmarkSection.youtube,
        title: 'System Design & Linux',
        description: 'Networking, containers, desktop Wayland and databases',
        externalId: 'PL_DEMO_SYSTEMS',
        order: 1,
        createdAt: DateTime.utc(2025, 11, 4),
        updatedAt: DateTime.utc(2026, 10, 14),
      ),
      BookmarkCollection(
        id: 'demo_yt_watch_later',
        section: BookmarkSection.youtube,
        title: 'Watch Later Queue',
        description: 'Saved talks and conference sessions',
        externalId: 'PL_DEMO_WATCH_LATER',
        order: 2,
        createdAt: DateTime.utc(2026, 2, 1),
        updatedAt: DateTime.utc(2026, 12, 12),
      ),
    ];
  }

  List<BookmarkItem> _demoYouTubeItems() {
    return <BookmarkItem>[
      BookmarkItem(
        id: 'demo_yt_1',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_flutter',
        title: 'Adaptive Apps in Flutter across Mobile, Foldable & Desktop',
        url: UrlUtils.youtubeWatchUrl('1xipg02Wu8s'),
        subtitle: 'Flutter',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('1xipg02Wu8s'),
        notes: 'LayoutBuilder breakpoint patterns and two-pane splits',
        tags: const <String>['flutter', 'adaptive', 'desktop'],
        order: 0,
        addedAt: DateTime.utc(2026, 11, 18, 14, 30),
        updatedAt: DateTime.utc(2026, 11, 20, 9, 0),
        publishedAt: DateTime.utc(2026, 5, 14),
        durationSeconds: 1420,
        externalId: 'UExfREVNT19GTFVUVEVSXzE',
      ),
      BookmarkItem(
        id: 'demo_yt_2',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_flutter',
        title: 'Rendering Pipeline & Impeller Internals',
        url: UrlUtils.youtubeWatchUrl('984RYn8d4_M'),
        subtitle: 'Google Developers',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('984RYn8d4_M'),
        tags: const <String>['impeller', 'performance'],
        order: 1,
        addedAt: DateTime.utc(2026, 10, 8, 18, 15),
        updatedAt: DateTime.utc(2026, 10, 8, 18, 15),
        publishedAt: DateTime.utc(2026, 3, 21),
        durationSeconds: 1865,
        externalId: 'UExfREVNT19GTFVUVEVSXzI',
      ),
      BookmarkItem(
        id: 'demo_yt_3',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_flutter',
        title: 'Dart 3 Patterns & Isolates in Practice',
        url: UrlUtils.youtubeWatchUrl('K6J1A7b9Q2s'),
        subtitle: 'Dart Official',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('K6J1A7b9Q2s'),
        tags: const <String>['dart', 'isolates'],
        order: 2,
        addedAt: DateTime.utc(2026, 8, 25, 11, 40),
        updatedAt: DateTime.utc(2026, 9, 1, 10, 0),
        publishedAt: DateTime.utc(2025, 12, 5),
        durationSeconds: 1125,
        externalId: 'UExfREVNT19GTFVUVEVSXzM',
      ),
      BookmarkItem(
        id: 'demo_yt_4',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_systems',
        title: 'Wayland Compositors Explained for Desktop Engineers',
        url: UrlUtils.youtubeWatchUrl('mV4jF3kL8pQ'),
        subtitle: 'Linux Foundation',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('mV4jF3kL8pQ'),
        tags: const <String>['linux', 'wayland'],
        order: 0,
        addedAt: DateTime.utc(2026, 9, 12, 20, 10),
        updatedAt: DateTime.utc(2026, 10, 14, 15, 0),
        publishedAt: DateTime.utc(2026, 1, 19),
        durationSeconds: 2410,
        externalId: 'UExfREVNT19TWVNURU1TXzE',
      ),
      BookmarkItem(
        id: 'demo_yt_5',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_systems',
        title: 'OAuth 2.0 PKCE & Loopback Redirects for Native Apps',
        url: UrlUtils.youtubeWatchUrl('rT2wP9nV4xY'),
        subtitle: 'Security Weekly',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('rT2wP9nV4xY'),
        tags: const <String>['oauth', 'security'],
        order: 1,
        addedAt: DateTime.utc(2026, 7, 3, 12, 0),
        updatedAt: DateTime.utc(2026, 7, 3, 12, 0),
        publishedAt: DateTime.utc(2025, 10, 29),
        durationSeconds: 980,
        externalId: 'UExfREVNT19TWVNURU1TXzI',
      ),
      BookmarkItem(
        id: 'demo_yt_deleted',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_systems',
        title: 'Deleted video',
        url: UrlUtils.youtubeWatchUrl('dElEtEd0001'),
        subtitle: 'YouTube',
        notes: 'This video is unavailable.',
        order: 2,
        addedAt: DateTime.utc(2026, 4, 15, 9, 0),
        updatedAt: DateTime.utc(2026, 4, 15, 9, 0),
        externalId: 'UExfREVNT19TWVNURU1TXzNfREVMRVRFRA',
      ),
      BookmarkItem(
        id: 'demo_yt_6',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_watch_later',
        title: 'Designing Keyboard-First Desktop Workflows',
        url: UrlUtils.youtubeWatchUrl('qW7eR5tY8uI'),
        subtitle: 'Design Systems Conf',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('qW7eR5tY8uI'),
        tags: const <String>['ux', 'desktop'],
        order: 0,
        addedAt: DateTime.utc(2026, 12, 11, 21, 5),
        updatedAt: DateTime.utc(2026, 12, 12, 8, 45),
        publishedAt: DateTime.utc(2026, 11, 28),
        durationSeconds: 1640,
        externalId: 'UExfREVNT19XQVRDSF8x',
      ),
    ];
  }

  List<BookmarkCollection> _demoChromeCollections() {
    return <BookmarkCollection>[
      BookmarkCollection(
        id: 'demo_chr_bar',
        section: BookmarkSection.chrome,
        title: 'Bookmarks Bar',
        externalId: '1',
        order: 0,
        createdAt: DateTime.utc(2024, 6, 1),
        updatedAt: DateTime.utc(2026, 12, 10),
      ),
      BookmarkCollection(
        id: 'demo_chr_dev',
        section: BookmarkSection.chrome,
        parentId: 'demo_chr_bar',
        title: 'Engineering & Docs',
        externalId: '10',
        order: 1,
        createdAt: DateTime.utc(2025, 3, 15),
        updatedAt: DateTime.utc(2026, 12, 5),
      ),
      BookmarkCollection(
        id: 'demo_chr_other',
        section: BookmarkSection.chrome,
        title: 'Reading List',
        externalId: '2',
        order: 2,
        createdAt: DateTime.utc(2025, 8, 20),
        updatedAt: DateTime.utc(2026, 11, 28),
      ),
    ];
  }

  List<BookmarkItem> _demoChromeItems() {
    return <BookmarkItem>[
      BookmarkItem(
        id: 'demo_chr_1',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_bar',
        title: 'Flutter API Reference',
        url: 'https://api.flutter.dev/',
        subtitle: 'api.flutter.dev',
        tags: const <String>['docs', 'flutter'],
        order: 0,
        addedAt: DateTime.utc(2025, 4, 10, 9, 15),
        updatedAt: DateTime.utc(2026, 12, 10, 14, 0),
        externalId: '101',
      ),
      BookmarkItem(
        id: 'demo_chr_2',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_bar',
        title: 'YouTube Data API v3 Reference',
        url: 'https://developers.google.com/youtube/v3/docs',
        subtitle: 'developers.google.com',
        tags: const <String>['youtube', 'api'],
        order: 1,
        addedAt: DateTime.utc(2026, 6, 18, 16, 20),
        updatedAt: DateTime.utc(2026, 11, 3, 11, 10),
        externalId: '102',
      ),
      BookmarkItem(
        id: 'demo_chr_3',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_dev',
        title: 'pub.dev — Dart & Flutter Packages',
        url: 'https://pub.dev/',
        subtitle: 'pub.dev',
        tags: const <String>['packages', 'dart'],
        order: 0,
        addedAt: DateTime.utc(2025, 5, 22, 13, 0),
        updatedAt: DateTime.utc(2026, 12, 5, 19, 30),
        externalId: '103',
      ),
      BookmarkItem(
        id: 'demo_chr_4',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_dev',
        title: 'RFC 8252: OAuth 2.0 for Native Apps',
        url: 'https://datatracker.ietf.org/doc/html/rfc8252',
        subtitle: 'datatracker.ietf.org',
        tags: const <String>['oauth', 'rfc'],
        order: 1,
        addedAt: DateTime.utc(2026, 3, 11, 10, 45),
        updatedAt: DateTime.utc(2026, 3, 11, 10, 45),
        externalId: '104',
      ),
      BookmarkItem(
        id: 'demo_chr_5',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_other',
        title: 'Material 3 Design Guidelines',
        url: 'https://m3.material.io/',
        subtitle: 'm3.material.io',
        tags: const <String>['design', 'm3'],
        order: 0,
        addedAt: DateTime.utc(2026, 1, 19, 8, 0),
        updatedAt: DateTime.utc(2026, 11, 28, 17, 25),
        externalId: '105',
      ),
      BookmarkItem(
        id: 'demo_chr_6',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_other',
        title: 'ArchWiki — Wayland Desktop Guide',
        url: 'https://wiki.archlinux.org/title/Wayland',
        subtitle: 'wiki.archlinux.org',
        tags: const <String>['linux', 'wayland'],
        order: 1,
        addedAt: DateTime.utc(2026, 9, 2, 22, 10),
        updatedAt: DateTime.utc(2026, 9, 2, 22, 10),
        externalId: '106',
      ),
      BookmarkItem(
        id: 'demo_chr_7',
        section: BookmarkSection.chrome,
        collectionId: 'demo_chr_other',
        title: 'Dart Language Tour (Legacy Link)',
        url: 'http://dart.dev/language?utm_source=newsletter&utm_medium=email',
        subtitle: 'dart.dev',
        tags: const <String>['dart'],
        order: 2,
        addedAt: DateTime.utc(2025, 11, 12, 10, 30),
        updatedAt: DateTime.utc(2025, 11, 12, 10, 30),
        externalId: '107',
      ),
    ];
  }

  List<YouTubeSubscription> buildDemoSubscriptions({DateTime? now}) {
    final base = (now ?? DateTime.now()).toUtc();
    DateTime ago({int months = 0, int days = 0}) => DateTime.utc(
      base.year,
      base.month - months,
      base.day - days,
      base.hour,
    );

    return <YouTubeSubscription>[
      YouTubeSubscription(
        subscriptionId: 'demo_sub_1',
        channelId: 'UC_DEMO_FLUTTER',
        channelTitle: 'Flutter Dev Weekly',
        subscribedAt: ago(months: 24),
        lastUploadAt: ago(days: 5),
        lastVideoTitle: 'Material 3 Expressive in Desktop Apps',
        videoCount: 148,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_2',
        channelId: 'UC_DEMO_RUST_8M',
        channelTitle: 'Systems Notebook',
        subscribedAt: ago(months: 20),
        lastUploadAt: ago(months: 8),
        lastVideoTitle: 'Async IO Benchmarks on Linux',
        videoCount: 42,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_3',
        channelId: 'UC_DEMO_ARCHIVED_16M',
        channelTitle: 'Retro Terminal Lab',
        subscribedAt: ago(months: 36),
        lastUploadAt: ago(months: 16),
        lastVideoTitle: 'Building a TUI File Manager',
        videoCount: 19,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_4',
        channelId: 'UC_DEMO_DORMANT_30M',
        channelTitle: 'Classic Synth Archive',
        subscribedAt: ago(months: 48),
        lastUploadAt: ago(months: 30),
        lastVideoTitle: '1980s FM Patch Walkthrough',
        videoCount: 7,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_5',
        channelId: 'UC_DEMO_EMPTY_0',
        channelTitle: 'Placeholder Channel',
        subscribedAt: ago(months: 14),
        lastUploadAt: null,
        videoCount: 0,
      ),
    ];
  }
}
