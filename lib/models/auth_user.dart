import 'bookmark_section.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.isDemo = false,
    this.youtubeEnabled = false,
    this.chromeEnabled = false,
    this.chromeAccessDenied = false,
    this.chromeProfilePath,
    this.chromeProfileLabel,
    this.chromeDiagnostic,
    this.youtubeChannelTitle,
    this.youtubeDiagnostic,
    this.lastCheckedAt,
  });

  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool isDemo;
  final bool youtubeEnabled;
  final bool chromeEnabled;
  final bool chromeAccessDenied;
  final String? chromeProfilePath;
  final String? chromeProfileLabel;
  final String? chromeDiagnostic;
  final String? youtubeChannelTitle;
  final String? youtubeDiagnostic;
  final DateTime? lastCheckedAt;

  bool hasSection(BookmarkSection section) => switch (section) {
    BookmarkSection.youtube => youtubeEnabled,
    BookmarkSection.chrome => chromeEnabled,
  };

  BookmarkSection? get firstEnabledSection {
    if (youtubeEnabled) return BookmarkSection.youtube;
    if (chromeEnabled) return BookmarkSection.chrome;
    return null;
  }

  AuthUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    bool clearPhotoUrl = false,
    bool? isDemo,
    bool? youtubeEnabled,
    bool? chromeEnabled,
    bool? chromeAccessDenied,
    String? chromeProfilePath,
    bool clearChromeProfilePath = false,
    String? chromeProfileLabel,
    bool clearChromeProfileLabel = false,
    String? chromeDiagnostic,
    bool clearChromeDiagnostic = false,
    String? youtubeChannelTitle,
    bool clearYouTubeChannelTitle = false,
    String? youtubeDiagnostic,
    bool clearYouTubeDiagnostic = false,
    DateTime? lastCheckedAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      isDemo: isDemo ?? this.isDemo,
      youtubeEnabled: youtubeEnabled ?? this.youtubeEnabled,
      chromeEnabled: chromeEnabled ?? this.chromeEnabled,
      chromeAccessDenied: chromeAccessDenied ?? this.chromeAccessDenied,
      chromeProfilePath: clearChromeProfilePath
          ? null
          : (chromeProfilePath ?? this.chromeProfilePath),
      chromeProfileLabel: clearChromeProfileLabel
          ? null
          : (chromeProfileLabel ?? this.chromeProfileLabel),
      chromeDiagnostic: clearChromeDiagnostic
          ? null
          : (chromeDiagnostic ?? this.chromeDiagnostic),
      youtubeChannelTitle: clearYouTubeChannelTitle
          ? null
          : (youtubeChannelTitle ?? this.youtubeChannelTitle),
      youtubeDiagnostic: clearYouTubeDiagnostic
          ? null
          : (youtubeDiagnostic ?? this.youtubeDiagnostic),
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isDemo': isDemo,
      'youtubeEnabled': youtubeEnabled,
      'chromeEnabled': chromeEnabled,
      'chromeAccessDenied': chromeAccessDenied,
      'chromeProfilePath': chromeProfilePath,
      'chromeProfileLabel': chromeProfileLabel,
      'chromeDiagnostic': chromeDiagnostic,
      'youtubeChannelTitle': youtubeChannelTitle,
      'youtubeDiagnostic': youtubeDiagnostic,
      'lastCheckedAt': lastCheckedAt?.toUtc().toIso8601String(),
    };
  }

  factory AuthUser.fromMap(Map<String, dynamic> map) {
    final lastCheckedRaw = map['lastCheckedAt'] as String?;
    return AuthUser(
      id: (map['id'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
      photoUrl: map['photoUrl'] as String?,
      isDemo: (map['isDemo'] as bool?) ?? false,
      youtubeEnabled: (map['youtubeEnabled'] as bool?) ?? false,
      chromeEnabled: (map['chromeEnabled'] as bool?) ?? false,
      chromeAccessDenied: (map['chromeAccessDenied'] as bool?) ?? false,
      chromeProfilePath: map['chromeProfilePath'] as String?,
      chromeProfileLabel: map['chromeProfileLabel'] as String?,
      chromeDiagnostic: map['chromeDiagnostic'] as String?,
      youtubeChannelTitle: map['youtubeChannelTitle'] as String?,
      youtubeDiagnostic: map['youtubeDiagnostic'] as String?,
      lastCheckedAt: lastCheckedRaw != null
          ? DateTime.tryParse(lastCheckedRaw)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthUser &&
            other.id == id &&
            other.email == email &&
            other.displayName == displayName &&
            other.photoUrl == photoUrl &&
            other.isDemo == isDemo &&
            other.youtubeEnabled == youtubeEnabled &&
            other.chromeEnabled == chromeEnabled &&
            other.chromeAccessDenied == chromeAccessDenied &&
            other.chromeProfilePath == chromeProfilePath &&
            other.chromeProfileLabel == chromeProfileLabel &&
            other.chromeDiagnostic == chromeDiagnostic &&
            other.youtubeChannelTitle == youtubeChannelTitle &&
            other.youtubeDiagnostic == youtubeDiagnostic &&
            other.lastCheckedAt == lastCheckedAt);
  }

  @override
  int get hashCode => Object.hash(
    id,
    email,
    displayName,
    photoUrl,
    isDemo,
    youtubeEnabled,
    chromeEnabled,
    chromeAccessDenied,
    chromeProfilePath,
    chromeProfileLabel,
    chromeDiagnostic,
    youtubeChannelTitle,
    youtubeDiagnostic,
    lastCheckedAt,
  );
}
