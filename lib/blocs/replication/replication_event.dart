part of 'replication_bloc.dart';

/// Base class for all replication events in the offline-first synchronization system.
/// 
/// Events represent different types of sync operations that can be performed:
/// - [RplQueued]: Push local changes to server
/// - [RplPolled]: Pull updates from server (app resume)
/// - [RplStarted]: Full bidirectional sync (startup/reconnection)
/// - [RplLoggedOut]: Cleanup and logout with final data push
abstract class ReplicationEvent extends Equatable {
  const ReplicationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to queue local changes for push to the remote server.
/// 
/// This is a send-only operation that doesn't pull updates from the server.
/// Typically used when local data modifications need to be synchronized.
/// 
/// The [onComplete] callback is executed after the operation completes
/// (regardless of success/failure) to reset any pending replication flags.
/// 
/// Example usage:
/// ```dart
/// bloc.add(RplQueued(onComplete: () => setState(() => _isPending = false)));
/// ```
class RplQueued extends ReplicationEvent {
  final void Function()? onComplete;
  
  const RplQueued({this.onComplete});
  
  @override
  List<Object?> get props => [onComplete];
}

/// Event to start a complete bidirectional synchronization.
/// 
/// This performs both send and receive operations for full data sync.
/// Typically triggered on:
/// - App startup and first launch
/// - Network connectivity restoration
/// - Account selection or switching
/// - Manual refresh by user
/// 
/// Includes automatic database version checking and will trigger logout
/// if a newer schema version is detected on the server.
/// 
/// Parameters:
/// - [all]: When `true`, performs full sync of all data. When `false` (default),
///   only syncs incremental changes since last successful operation.
/// 
/// Example usage:
/// ```dart
/// // Incremental sync (default)
/// bloc.add(RplStarted());
/// 
/// // Full data sync
/// bloc.add(RplStarted(all: true));
/// ```
class RplStarted extends ReplicationEvent {
  final bool all;

  const RplStarted({this.all = false});

  @override
  List<Object?> get props => [all];

  @override
  String toString() => 'RplStarted { all: $all }';
}

/// Event to poll for updates from the remote server.
/// 
/// This is a receive-only operation that pulls data without sending local changes.
/// Designed for lightweight updates when the app resumes from background,
/// avoiding unnecessary full synchronization.
/// 
/// Should NOT be used when a complete sync has recently occurred (startup,
/// reconnection) as it would create redundant network requests.
/// 
/// Parameters:
/// - [all]: When `true`, fetches all data from server. When `false` (default),
///   only fetches incremental changes since last successful receive operation.
/// 
/// Example usage:
/// ```dart
/// // Incremental polling (default, most common)
/// bloc.add(RplPolled());
/// 
/// // Full data poll (recovery scenarios)
/// bloc.add(RplPolled(all: true));
/// ```
class RplPolled extends ReplicationEvent {
  final bool all;

  const RplPolled({this.all = false});

  @override
  List<Object?> get props => [all];

  @override
  String toString() => 'RplPolled { all: $all }';}

/// Event to perform logout with final data synchronization.
/// 
/// This operation ensures no local data is lost during logout by:
/// 1. Sending any pending local changes to the server
/// 2. Clearing all local storage (Hive boxes, cached data)
/// 3. Triggering authentication revocation
/// 
/// The logout process (auth revocation) always occurs regardless of
/// network operation success to ensure the user is logged out even
/// if sync operations fail.
/// 
/// Typically triggered when:
/// - User manually logs out
/// - Auth token expires or becomes invalid
/// - Database schema version mismatch detected
/// 
/// Example usage:
/// ```dart
/// bloc.add(RplLoggedOut());
/// ```
class RplLoggedOut extends ReplicationEvent {
  const RplLoggedOut();
}
