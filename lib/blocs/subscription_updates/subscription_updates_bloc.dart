import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:repository/repository.dart';

part 'subscription_updates_event.dart';

part 'subscription_updates_state.dart';

/// Manages subscription update checking independent of ReplicationBloc.
///
/// This BLoC checks for updates to subscribed collections by calling the public
/// metadata API endpoint. It works for both AccessLocal and AccessRemote users
/// since the endpoint is public.
///
/// Features:
/// - Debouncing (1 minute cooldown between checks)
/// - Timeout protection via CollectionService HTTP client
/// - Works on all platforms (web + mobile)
/// - Auto-triggers once on initial TagsBloc load
/// - Auto-triggers on ReplicationSuccess (mobile only, for AccessRemote users)
/// - Targeted flag clearing for efficient post-sync updates
class SubscriptionUpdatesBloc
    extends Bloc<SubscriptionUpdatesEvent, SubscriptionUpdatesState> {
  static final _log = Logger('SubscriptionUpdatesBloc');
  DateTime? _lastCheckTime;
  static const _checkCooldown = Duration(minutes: 1);
  static const _defaultTagsLoadTimeout = Duration(seconds: 10);
  late final StreamSubscription<EntitiesState<TagEntity>> _tagsSubscription;
  StreamSubscription<ReplicationState>? _replicationSubscription;

  /// Timeout for waiting for tags to load. Can be overridden for testing.
  @visibleForTesting
  Duration tagsLoadTimeout = _defaultTagsLoadTimeout;

  SubscriptionUpdatesBloc() : super(const SubscriptionUpdatesInitial()) {
    on<SubscriptionUpdatesCheck>(_onCheck);
    on<SubscriptionUpdatesCleared>(_onCleared);
    on<SubscriptionUpdatesClearedForTag>(_onClearedForTag);

    // Listen to TagsBloc and auto-trigger check when tags become available (ONCE only)
    // Use .where().take(1) to only trigger on the first EntitiesLoadSuccess
    _tagsSubscription = I<TagsBloc>()
        .stream
        .where((state) => state is EntitiesLoadSuccess<TagEntity>)
        .take(1)
        .listen((state) {
      _log.fine('TagsBloc loaded, triggering one-time auto-check');
      add(const SubscriptionUpdatesCheck());
    });

    // Listen to ReplicationBloc success (mobile only)
    // ReplicationSuccess only fires for AccessRemote (all triggers are already guarded)
    // Covers: app resume, connectivity restored, manual button press
    // Allows skipping direct triggers for mobile + AccessRemote users
    if (!kIsWeb) {
      _replicationSubscription = I<ReplicationBloc>().stream.listen((state) {
        if (state is ReplicationSuccess) {
          _log.fine(
              'ReplicationSuccess detected, triggering subscription check');
          add(const SubscriptionUpdatesCheck());
        }
      });
    }
  }

  /// Waits for TagsBloc to reach EntitiesLoadSuccess state.
  ///
  /// Returns immediately if already loaded, otherwise waits up to [tagsLoadTimeout].
  /// Returns null if timeout is reached without tags loading.
  Future<EntitiesLoadSuccess<TagEntity>?> _waitForTagsLoad() async {
    final tagsBloc = I<TagsBloc>();
    final currentState = tagsBloc.state;
    if (currentState is EntitiesLoadSuccess<TagEntity>) {
      return currentState;
    }

    _log.fine('Tags not loaded yet, waiting...');
    try {
      final loadedState = await tagsBloc.stream
          .where((state) => state is EntitiesLoadSuccess<TagEntity>)
          .first
          .timeout(tagsLoadTimeout);
      return loadedState as EntitiesLoadSuccess<TagEntity>;
    } on TimeoutException {
      _log.warning('Timeout waiting for tags to load');
      return null;
    }
  }

  Future<void> _onCheck(
    SubscriptionUpdatesCheck event,
    Emitter<SubscriptionUpdatesState> emit,
  ) async {
    // Debounce: Skip if checked recently
    if (_lastCheckTime != null &&
        DateTime.now().difference(_lastCheckTime!) < _checkCooldown) {
      _log.fine('Skipping check - cooldown active');
      return;
    }

    // Get subscriptions from TagsBloc, waiting if not yet loaded
    final tagsState = await _waitForTagsLoad();
    if (tagsState == null) {
      _log.fine('Tags not loaded within timeout, skipping check');
      emit(const SubscriptionUpdatesNone());
      return;
    }

    final subscriptions = tagsState.items
        .where((t) => t.isFromSubscription && !t.deleted)
        .toList();

    if (subscriptions.isEmpty) {
      emit(const SubscriptionUpdatesNone());
      return;
    }

    emit(const SubscriptionUpdatesChecking());
    _lastCheckTime = DateTime.now();

    try {
      // HTTP request with timeout already handled by CollectionService
      // Works for BOTH AccessLocal and AccessRemote (public API)
      // Works on ALL platforms (web + mobile)
      final flags =
          await I<SubscriptionService>().checkAllForUpdates(subscriptions);

      if (flags.isNotEmpty) {
        final totalUpdates =
            flags.values.where((hasUpdate) => hasUpdate).length;
        emit(SubscriptionUpdatesAvailable(flags, totalUpdates));
      } else {
        emit(const SubscriptionUpdatesNone());
      }
    } catch (e) {
      _log.warning('Subscription update check failed: $e');
      emit(SubscriptionUpdatesError(e.toString()));
    }
  }

  Future<void> _onCleared(
    SubscriptionUpdatesCleared event,
    Emitter<SubscriptionUpdatesState> emit,
  ) async {
    _lastCheckTime = null;
    emit(const SubscriptionUpdatesInitial());
  }

  Future<void> _onClearedForTag(
    SubscriptionUpdatesClearedForTag event,
    Emitter<SubscriptionUpdatesState> emit,
  ) async {
    // Only clear the flag for the specific tag, leave others untouched
    if (state is SubscriptionUpdatesAvailable) {
      final currentState = state as SubscriptionUpdatesAvailable;
      final updatedFlags = Map<int, bool>.from(currentState.updateFlags);
      updatedFlags[event.tagId] = false;

      final totalUpdates =
          updatedFlags.values.where((hasUpdate) => hasUpdate).length;
      if (totalUpdates > 0) {
        emit(SubscriptionUpdatesAvailable(updatedFlags, totalUpdates));
      } else {
        emit(const SubscriptionUpdatesNone());
      }
    }
  }

  @override
  Future<void> close() {
    _tagsSubscription.cancel();
    _replicationSubscription?.cancel();
    return super.close();
  }
}
