/// Exception thrown when authentication is suspended due to persistent auth failures.
///
/// This is thrown instead of calling Revoked() directly, allowing the caller
/// to handle differently based on platform (web vs mobile).
class AuthSuspendedException implements Exception {
  final String message;

  const AuthSuspendedException(this.message);

  @override
  String toString() => 'AuthSuspendedException: $message';
}
