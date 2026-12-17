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
        id: 'demo_yt_science',
        section: BookmarkSection.youtube,
        title: 'Popular Science & Engineering',
        description: 'Physics, biology and engineering explained by top science creators',
        externalId: 'PL_DEMO_SCIENCE',
        order: 0,
        createdAt: DateTime.utc(2025, 9, 10),
        updatedAt: DateTime.utc(2026, 12, 16),
      ),
      BookmarkCollection(
        id: 'demo_yt_usa_creators',
        section: BookmarkSection.youtube,
        title: 'Top American Creators',
        description: 'Science, engineering and tech from leading US YouTubers',
        externalId: 'PL_DEMO_CREATORS',
        order: 1,
        createdAt: DateTime.utc(2025, 11, 4),
        updatedAt: DateTime.utc(2026, 12, 16),
      ),
      BookmarkCollection(
        id: 'demo_yt_watch_later',
        section: BookmarkSection.youtube,
        title: 'Watch Later Queue',
        description: 'Saved science explainers and deep dives',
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
        collectionId: 'demo_yt_science',
        title: 'Why does everything important run on Linux?',
        url: UrlUtils.youtubeWatchUrl('QazQbr7aFWo'),
        subtitle: 'Veritasium',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('QazQbr7aFWo'),
        notes: 'Why Linux quietly powers so much of the modern world',
        tags: const <String>['linux', 'science'],
        order: 0,
        addedAt: DateTime.utc(2026, 12, 15, 14, 30),
        updatedAt: DateTime.utc(2026, 12, 16, 9, 0),
        publishedAt: DateTime.utc(2026, 12, 15),
        durationSeconds: 1420,
        externalId: 'UExfREVNT19GTFVUVEVSXzE',
      ),
      BookmarkItem(
        id: 'demo_yt_2',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_science',
        title: 'The Most Terrifying Virus on Earth',
        url: UrlUtils.youtubeWatchUrl('h_eoe--f5Jk'),
        subtitle: 'Kurzgesagt – In a Nutshell',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('h_eoe--f5Jk'),
        notes: 'An animated look at the viruses that shape life on Earth',
        tags: const <String>['biology', 'animation'],
        order: 1,
        addedAt: DateTime.utc(2026, 12, 15, 18, 15),
        updatedAt: DateTime.utc(2026, 12, 16, 10, 0),
        publishedAt: DateTime.utc(2026, 12, 15),
        durationSeconds: 640,
        externalId: 'UExfREVNT19GTFVUVEVSXzI',
      ),
      BookmarkItem(
        id: 'demo_yt_3',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_science',
        title: 'What produces most of the oxygen on Earth?',
        url: UrlUtils.youtubeWatchUrl('2i-S2N7cENw'),
        subtitle: 'Veritasium',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('2i-S2N7cENw'),
        tags: const <String>['biology', 'earth'],
        order: 2,
        addedAt: DateTime.utc(2026, 12, 9, 11, 40),
        updatedAt: DateTime.utc(2026, 12, 10, 10, 0),
        publishedAt: DateTime.utc(2026, 12, 9),
        durationSeconds: 1180,
        externalId: 'UExfREVNT19GTFVUVEVSXzM',
      ),
      BookmarkItem(
        id: 'demo_yt_4',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_usa_creators',
        title: 'The SECRET to Super Smell',
        url: UrlUtils.youtubeWatchUrl('C57hGV_qovw'),
        subtitle: 'Mark Rober',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('C57hGV_qovw'),
        tags: const <String>['engineering', 'science'],
        order: 0,
        addedAt: DateTime.utc(2026, 12, 16, 20, 10),
        updatedAt: DateTime.utc(2026, 12, 16, 21, 0),
        publishedAt: DateTime.utc(2026, 12, 16),
        durationSeconds: 1320,
        externalId: 'UExfREVNT19TWVNURU1TXzE',
      ),
      BookmarkItem(
        id: 'demo_yt_5',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_usa_creators',
        title: 'The Earth Is Crashing Into Something',
        url: UrlUtils.youtubeWatchUrl('dHW0eJA9cwA'),
        subtitle: 'Cleo Abram',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('dHW0eJA9cwA'),
        tags: const <String>['space', 'science'],
        order: 1,
        addedAt: DateTime.utc(2026, 12, 14, 12, 0),
        updatedAt: DateTime.utc(2026, 12, 15, 12, 0),
        publishedAt: DateTime.utc(2026, 12, 14),
        durationSeconds: 900,
        externalId: 'UExfREVNT19TWVNURU1TXzI',
      ),
      BookmarkItem(
        id: 'demo_yt_deleted',
        section: BookmarkSection.youtube,
        collectionId: 'demo_yt_usa_creators',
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
        title: 'I Can Only See It When I Look AWAY',
        url: UrlUtils.youtubeWatchUrl('3ibo0pnwpr8'),
        subtitle: 'Vsauce',
        thumbnailUrl: UrlUtils.youtubeThumbnailUrl('3ibo0pnwpr8'),
        tags: const <String>['psychology', 'science'],
        order: 0,
        addedAt: DateTime.utc(2026, 11, 27, 21, 5),
        updatedAt: DateTime.utc(2026, 11, 28, 8, 45),
        publishedAt: DateTime.utc(2026, 11, 27),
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
        channelId: 'UCHnyfMqiRRG1u-2MsSQLbXA',
        channelTitle: 'Veritasium',
        subscribedAt: ago(months: 24),
        lastUploadAt: ago(days: 5),
        lastVideoTitle: 'Why does everything important run on Linux?',
        videoCount: 389,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_2',
        channelId: 'UCY1kMZp36IQSyNx_9h4mpCg',
        channelTitle: 'Mark Rober',
        subscribedAt: ago(months: 20),
        lastUploadAt: ago(months: 8),
        lastVideoTitle: 'The SECRET to Super Smell',
        videoCount: 158,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_3',
        channelId: 'UCsXVk37bltHxD1rDPwtNM8Q',
        channelTitle: 'Kurzgesagt – In a Nutshell',
        subscribedAt: ago(months: 36),
        lastUploadAt: ago(months: 16),
        lastVideoTitle: 'The Most Terrifying Virus on Earth',
        videoCount: 265,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_4',
        channelId: 'UC6nSFpj9HTCZ5t-N3Rm3-HA',
        channelTitle: 'Vsauce',
        subscribedAt: ago(months: 48),
        lastUploadAt: ago(months: 30),
        lastVideoTitle: 'I Can Only See It When I Look AWAY',
        videoCount: 526,
      ),
      YouTubeSubscription(
        subscriptionId: 'demo_sub_5',
        channelId: 'UCs4aHmggTfFrpkPcWSaBN9g',
        channelTitle: 'PBS Infinite Series',
        subscribedAt: ago(months: 60),
        lastUploadAt: ago(months: 100),
        lastVideoTitle: 'The End of An Infinite Series',
        videoCount: 67,
      ),
    ];
  }
}
