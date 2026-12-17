class YouTubeSubscription {
  const YouTubeSubscription({
    required this.subscriptionId,
    required this.channelId,
    required this.channelTitle,
    this.thumbnailUrl,
    this.subscribedAt,
    this.lastUploadAt,
    this.lastVideoTitle,
    this.videoCount,
  });

  final String subscriptionId;
  final String channelId;
  final String channelTitle;
  final String? thumbnailUrl;
  final DateTime? subscribedAt;
  final DateTime? lastUploadAt;
  final String? lastVideoTitle;
  final int? videoCount;

  String get channelUrl => 'https://www.youtube.com/channel/$channelId';

  bool isInactiveBefore(DateTime cutoff) {
    final last = lastUploadAt;
    if (last == null) return videoCount == 0;
    return last.isBefore(cutoff);
  }

  static DateTime cutoffForMonths(int months, {DateTime? now}) {
    final base = (now ?? DateTime.now()).toUtc();
    return DateTime.utc(
      base.year,
      base.month - months,
      base.day,
      base.hour,
      base.minute,
      base.second,
    );
  }

  YouTubeSubscription copyWith({
    DateTime? lastUploadAt,
    String? lastVideoTitle,
    int? videoCount,
  }) {
    return YouTubeSubscription(
      subscriptionId: subscriptionId,
      channelId: channelId,
      channelTitle: channelTitle,
      thumbnailUrl: thumbnailUrl,
      subscribedAt: subscribedAt,
      lastUploadAt: lastUploadAt ?? this.lastUploadAt,
      lastVideoTitle: lastVideoTitle ?? this.lastVideoTitle,
      videoCount: videoCount ?? this.videoCount,
    );
  }
}
