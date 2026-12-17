class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    this.refreshToken,
    this.idToken,
    this.expiresAt,
    this.scopes = const <String>[],
  });

  final String accessToken;
  final String? refreshToken;
  final String? idToken;
  final DateTime? expiresAt;
  final List<String> scopes;

  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return false;
    return DateTime.now().toUtc().isAfter(
      expiry.toUtc().subtract(const Duration(minutes: 2)),
    );
  }

  AuthTokens copyWith({
    String? accessToken,
    String? refreshToken,
    String? idToken,
    DateTime? expiresAt,
    List<String>? scopes,
  }) {
    return AuthTokens(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      idToken: idToken ?? this.idToken,
      expiresAt: expiresAt ?? this.expiresAt,
      scopes: scopes ?? this.scopes,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'idToken': idToken,
      'expiresAt': expiresAt?.toUtc().toIso8601String(),
      'scopes': scopes,
    };
  }

  factory AuthTokens.fromMap(Map<String, dynamic> map) {
    final expiresRaw = map['expiresAt'] as String?;
    final rawScopes = map['scopes'];
    return AuthTokens(
      accessToken: (map['accessToken'] as String?) ?? '',
      refreshToken: map['refreshToken'] as String?,
      idToken: map['idToken'] as String?,
      expiresAt: expiresRaw != null ? DateTime.tryParse(expiresRaw) : null,
      scopes: rawScopes is List
          ? rawScopes.whereType<String>().toList(growable: false)
          : const <String>[],
    );
  }
}
