/// Exception thrown on mobile when authentication is suspended due to persistent auth failures.
///
/// **Mobile-only**: On web, [AuthService] handles auth failures directly via `Revoked()` +
/// `MessageException` since there's no local data to preserve.
///
/// **Thrown when**:
/// - Token refresh succeeds but the retry still returns 403 (account issue)
/// - Token refresh fails completely
///
/// **Caught by**: [ReplicationBloc], which emits [ReplicationSuspended] state.
/// This suspends automatic sync and prompts the user to export data before logging out.
///
/// See also:
/// - [AuthService._failAuth] - where this is thrown
/// - [ReplicationSuspended] - the resulting bloc state
class AuthSuspendedException implements Exception {
  final String message;

  const AuthSuspendedException(this.message);

  @override
  String toString() => 'AuthSuspendedException: $message';
}
