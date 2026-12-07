class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  /// Parses login, register, and refresh payloads:
  /// `{ "data": { "token": "...", "refresh_token": "..." } }`.
  static AuthTokens? tryParse(dynamic json) {
    final root = _asMap(json);
    if (root == null) return null;

    final data = _asMap(root['data']) ?? root;
    final accessToken = data['token']?.toString();
    if (accessToken == null || accessToken.isEmpty) return null;

    return AuthTokens(
      accessToken: accessToken,
      refreshToken: data['refresh_token']?.toString() ?? '',
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }
}
