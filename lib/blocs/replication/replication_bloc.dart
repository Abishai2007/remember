import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:repository/repository.dart';

part 'replication_event.dart';
part 'replication_state.dart';

/// Manages data synchronization between local storage and remote server in an offline-first architecture.
/// 
/// The ReplicationBloc coordinates various types of sync operations:
/// - Full bidirectional sync on startup, reconnection, and account changes
/// - Pull-only updates on app resume
/// - Push-only operations for sending local changes
/// - Logout cleanup with data removal
/// 
/// Uses sequential processing to prevent concurrent replication operations that could
/// cause data corruption or ANR issues. All operations are handled through the
/// [ReplicationService] which manages the actual HTTP requests and local storage.
/// 
/// State transitions:
/// - [ReplicationInitial] → [ReplicationInProgress] → [ReplicationSuccess/ReplicationFailure]
/// - [ReplicationDirty] indicates local changes need to be pushed to server
/// 
/// Integration points:
/// - Triggered by connectivity changes in AccountsBloc
/// - App resume events in App class
/// - Manual sync via ReplicationButton widget
/// - Database version changes requiring full resync
class ReplicationBloc extends Bloc<ReplicationEvent, ReplicationState> {
  static final _log = Logger('ReplicationBloc');
  
  ReplicationBloc() : super(ReplicationInitial()) {
    on<ReplicationEvent>(
            (event, emit) => emit.forEach(mapEventToState(event),
            onData: (ReplicationState result) => result),
        transformer: sequential());
  }

  /// Routes incoming events to their appropriate handlers.
  /// 
  /// Uses sequential processing to ensure only one replication operation
  /// runs at a time, preventing race conditions and ANR issues.
  Stream<ReplicationState> mapEventToState(ReplicationEvent event) async* {
    if (event is RplQueued) {
      yield* mapQueuedToState(event);
    } else if (event is RplPolled) {
      yield* mapPolledToState(event);
    } else if (event is RplStarted) {
      yield* mapStartedToState(event);
    } else if (event is RplLoggedOut) {
      yield* mapLoggedOutToState();
    }
  }

  /// Handles push-only operations to send local changes to the remote server.
  ///
  /// This operation only sends data and doesn't pull updates from the server.
  /// Triggered automatically after entity updates via debounced callback to
  /// efficiently coalesce multiple rapid changes into a single replication cycle.
  ///
  /// On success: transitions to [ReplicationSuccess]
  /// On failure: transitions to [ReplicationDirty] to indicate retry needed
  Stream<ReplicationState> mapQueuedToState(RplQueued event) async* {
    try {
      yield ReplicationInProgress();
      await ReplicationService().send();
      yield ReplicationSuccess();
    } on AuthSuspendedException catch (e) {
      _log.warning('Auth suspended during send: ${e.message}');
      yield ReplicationAuthSuspended(e.message);
    } on MessageException catch (e) {
      _log.fine(e.messages['messages']!.join('\n'));
      yield ReplicationDirty();
    }
  }

  /// Handles pull-only operations to receive updates from the remote server.
  /// 
  /// This operation only receives data and doesn't send local changes.
  /// Typically triggered on app resume to fetch the latest updates without
  /// performing a full sync.
  /// 
  /// Supports both incremental (default) and full sync modes via [event.all]:
  /// - `false`: Only fetch changes since last sync (efficient)
  /// - `true`: Fetch all data (used for recovery scenarios)
  /// 
  /// On success: transitions to [ReplicationSuccess]
  /// On failure: transitions to [ReplicationFailure] with error details
  Stream<ReplicationState> mapPolledToState(RplPolled event) async* {
    try {
      yield ReplicationInProgress();
      await ReplicationService().receive(all: event.all);
      yield ReplicationSuccess();
    } on AuthSuspendedException catch (e) {
      // Suspend sync and let user decide (export data, logout, or continue offline)
      // Note: Web doesn't use ReplicationBloc, so this path is mobile-only
      _log.warning('Auth suspended during poll: ${e.message}');
      yield ReplicationAuthSuspended(e.message);
    } on MessageException catch (e) {
      _log.fine(e.messages['messages']!.join('\n'));
      yield ReplicationFailure(e.messages);
    }
  }

  /// Handles full bidirectional synchronization operations.
  /// 
  /// This operation performs both send and receive operations for complete
  /// data synchronization. Typically triggered on:
  /// - App startup
  /// - Network reconnection
  /// - Account selection/changes
  /// - Manual refresh requests
  /// 
  /// Includes database version checking - if a new DB version is detected,
  /// it will trigger logout to clear local storage before sync.
  /// 
  /// Supports both incremental (default) and full sync modes via [event.all]:
  /// - `false`: Only sync changes since last operation (efficient)
  /// - `true`: Full data synchronization (used for initial sync or recovery)
  /// 
  /// On success: transitions to [ReplicationSuccess]
  /// On failure: transitions to [ReplicationFailure] with error details
  Stream<ReplicationState> mapStartedToState(RplStarted event) async* {
      if(I<Settings>().hasNewDbVersion) {
        yield* mapLoggedOutToState();
      }
    try {
      yield ReplicationInProgress();
      await ReplicationService().replicate(all: event.all);
      yield ReplicationSuccess();
    } on AuthSuspendedException catch (e) {
      // Suspend sync and let user decide (export data, logout, or continue offline)
      // Note: Web doesn't use ReplicationBloc, so this path is mobile-only
      _log.warning('Auth suspended during sync: ${e.message}');
      yield ReplicationAuthSuspended(e.message);
    } on MessageException catch (e) {
      _log.fine(e.messages['messages']!.join('\n'));
      yield ReplicationFailure(e.messages);
    }
  }

  /// Handles logout cleanup operations with data synchronization.
  /// 
  /// This operation performs a best-effort push of any local changes before
  /// clearing all local storage and triggering user logout. Ensures logout
  /// always completes successfully even when the backend is unavailable.
  /// 
  /// Process flow:
  /// 1. Attempt to send any pending local changes to server (best-effort)
  /// 2. Clear all local storage (Hive boxes, cached data)
  /// 3. Trigger authentication revocation
  /// 
  /// Uses timeout protection and catches ALL exceptions to ensure the BLoC
  /// stream always completes, preventing infinite hangs in sequential processing.
  Stream<ReplicationState> mapLoggedOutToState() async* {
    try {
      yield ReplicationInProgress();
      
      // Timeout wrapper for entire logout operation to prevent infinite hangs
      await Future(() async {
        // Try to send pending changes, but don't fail logout if it errors
        try {
          await ReplicationService().send();
        } catch (e) {
          _log.fine('Send failed during logout: $e');
          // Continue with logout regardless
        }
        
        // Clear local storage
        await ReplicationService().clearLocalStorage();
      }).timeout(const Duration(seconds: 15));
      
      yield ReplicationSuccess();
    } catch (e) {
      // Catch ALL exceptions, not just MessageException, to ensure stream completes
      _log.warning('Logout failed: $e');
      yield ReplicationFailure({
        'messages': ['Logout completed with errors: ${e.toString()}']
      });
    } finally {
      // Protect the Revoked() call to prevent secondary failures
      try {
        I<AuthBloc>().add(Revoked());
      } catch (e) {
        _log.severe('Failed to revoke authentication: $e');
      }
    }
  }
}
