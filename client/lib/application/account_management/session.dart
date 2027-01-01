/// The login of a user. Its tokens are kept by `CloudSync`.
class Session {
  const Session({required this.userId, required this.expiresAt});

  final String userId;

  /// When the access token expires. It is renewed silently by the next
  /// synchronization, so the user stays signed in.
  final DateTime expiresAt;
}
