class AccessToken {
  const AccessToken({required this.value, required this.expiresAt});

  final String value;
  final DateTime expiresAt;

  bool isExpired([DateTime? now]) => (now ?? DateTime.now()).isAfter(expiresAt);

  /// Never print the raw token.
  @override
  String toString() => 'AccessToken(redacted)';
}
