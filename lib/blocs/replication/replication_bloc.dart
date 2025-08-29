
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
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
  /// Typically triggered when local data changes need to be synchronized.
  /// 
  /// On success: transitions to [ReplicationSuccess]
  /// On failure: transitions to [ReplicationDirty] to indicate retry needed
  /// 
  /// The [event.onComplete] callback is always called regardless of outcome
  /// to reset any pending replication flags.
  Stream<ReplicationState> mapQueuedToState(RplQueued event) async* {
    try {
      yield ReplicationInProgress();
      await ReplicationService().send();
      yield ReplicationSuccess();
    } on MessageException catch (e) {
      debugPrint(e.messages['messages']!.join('\n'));
      yield ReplicationDirty();
    } finally {
      // Reset the replication flag regardless of success or failure
      event.onComplete?.call();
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
    } on MessageException catch (e) {
      debugPrint(e.messages['messages']!.join('\n'));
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
    } on MessageException catch (e) {
      debugPrint(e.messages['messages']!.join('\n'));
      yield ReplicationFailure(e.messages);
    }
  }

  /// Handles logout cleanup operations with data synchronization.
  /// 
  /// This operation performs a final push of any local changes before
  /// clearing all local storage and triggering user logout. Ensures no
  /// local data is lost during the logout process.
  /// 
  /// Process flow:
  /// 1. Send any pending local changes to server
  /// 2. Clear all local storage (Hive boxes, cached data)
  /// 3. Trigger authentication revocation
  /// 
  /// The authentication revocation ([Revoked] event) is always triggered
  /// in the finally block regardless of sync success/failure to ensure
  /// the user is logged out even if network operations fail.
  /// 
  /// On success: transitions to [ReplicationSuccess] then triggers logout
  /// On failure: transitions to [ReplicationFailure] but still triggers logout
  Stream<ReplicationState> mapLoggedOutToState() async* {
    try {
      yield ReplicationInProgress();
      await ReplicationService().send();
      
      // ROBUST CLEANUP: Close all boxes first to prevent access conflicts
      await Hive.close();
      
      // Now delete from disk - guaranteed to work since all boxes are closed
      await ReplicationService().clearLocalStorage();
      
      yield ReplicationSuccess();
    } on MessageException catch (e) {
      debugPrint(e.messages['messages']!.join('\n'));
      yield ReplicationFailure(e.messages);
    } finally {
      I<AuthBloc>().add(Revoked());
    }
  }
}
