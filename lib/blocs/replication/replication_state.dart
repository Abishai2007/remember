part of 'replication_bloc.dart';

/// Base class for all replication states in the offline-first synchronization system.
/// 
/// States represent the current status of data synchronization operations:
/// - [ReplicationInitial]: Starting state, no operations performed yet
/// - [ReplicationInProgress]: Sync operation currently running (show loading UI)
/// - [ReplicationSuccess]: Operation completed successfully
/// - [ReplicationFailure]: Operation failed with error details for user display
/// - [ReplicationDirty]: Local changes exist that need to be sent to server
/// 
/// UI Integration:
/// - Show loading indicators during [ReplicationInProgress]
/// - Display error messages from [ReplicationFailure.messages]
/// - Show sync status icons based on state transitions
/// - Handle retry logic on [ReplicationFailure] or [ReplicationDirty]
abstract class ReplicationState extends Equatable {

  const ReplicationState();

  @override
  List<Object?> get props => [];

  /// Whether sync can be started in this state.
  /// Returns false if sync is already in progress or auth is suspended.
  bool get canStartSync =>
      this is! ReplicationInProgress && this is! ReplicationAuthSuspended;
}

/// Initial state when ReplicationBloc is first created.
/// 
/// Indicates no replication operations have been performed yet.
/// This is the default state on app startup before any sync events.
class ReplicationInitial extends ReplicationState {}

/// State indicating local changes exist that need to be sent to the server.
/// 
/// This state occurs when a [RplQueued] (push) operation fails, meaning
/// local modifications haven't been synchronized. The UI should indicate
/// that data may be out of sync and provide retry options.
/// 
/// Common causes:
/// - Network connectivity issues during send operation
/// - Server authentication or permission errors
/// - Temporary server unavailability
class ReplicationDirty extends ReplicationState {}

/// State indicating a replication operation is currently in progress.
/// 
/// UI should display loading indicators and disable sync controls to prevent
/// concurrent operations. This state is used for all types of sync operations:
/// - [RplQueued]: Sending local changes
/// - [RplPolled]: Receiving remote updates  
/// - [RplStarted]: Full bidirectional sync
/// - [RplLoggedOut]: Logout with data cleanup
class ReplicationInProgress extends ReplicationState {}

/// State indicating the last replication operation completed successfully.
/// 
/// This applies to all operation types and means:
/// - Data is synchronized between local storage and server
/// - No known sync conflicts exist
/// - UI can show success indicators or hide loading states
class ReplicationSuccess extends ReplicationState {}

/// State indicating a replication operation failed with error details.
/// 
/// Contains structured error messages that can be displayed to the user
/// for debugging or retry guidance. The [messages] map groups errors
/// by category/type for better organization.
/// 
/// UI should:
/// - Display user-friendly error messages from [messages]
/// - Provide retry options for the failed operation
/// - Consider showing detailed error info in debug modes
/// 
/// Common error scenarios:
/// - Network connectivity issues
/// - Authentication/authorization failures  
/// - Server-side validation errors
/// - Data conflict or constraint violations
/// 
/// Example message structure:
/// ```dart
/// messages: {
///   'network': ['Connection timeout', 'DNS resolution failed'],
///   'validation': ['Invalid email format', 'Required field missing']
/// }
/// ```
class ReplicationFailure extends ReplicationState {
  final Map<String, List<String>> messages;

  const ReplicationFailure(this.messages);

  @override
  List<Object?> get props => [messages];

  @override
  String toString() {
    return 'ReplicationFailure { messages: $messages }';
  }
}

/// State indicating authentication is suspended due to persistent auth failures.
///
/// This state is used on mobile when:
/// - Token refresh succeeds but data requests still return 403 (account issue)
/// - Token refresh fails completely
///
/// Unlike [ReplicationFailure], this state suspends all automatic sync attempts
/// until the user manually logs out and logs back in. This prevents flooding
/// the server with failed requests.
///
/// The user can continue using the app offline with their local data and should
/// be prompted to:
/// - Export their data before it's potentially lost
/// - Log out and log back in to resolve the auth issue
///
/// On web, this state is NOT used - immediate logout occurs instead since
/// there's no local data persistence.
class ReplicationAuthSuspended extends ReplicationState {
  final String message;

  const ReplicationAuthSuspended(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'ReplicationAuthSuspended { message: $message }';
  }
}
