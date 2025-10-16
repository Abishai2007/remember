import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/util/platform_channel_guard.dart';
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
/// - ANR prevention via PlatformChannelGuard
/// - Works on all platforms (web + mobile)
/// - Independent of ReplicationBloc
/// - Auto-triggers when TagsBloc loads (solves startup race condition)
class SubscriptionUpdatesBloc
    extends Bloc<SubscriptionUpdatesEvent, SubscriptionUpdatesState> {
  static final _log = Logger('SubscriptionUpdatesBloc');
  DateTime? _lastCheckTime;
  static const _checkCooldown = Duration(minutes: 1);
  late final StreamSubscription<EntitiesState<TagEntity>> _tagsSubscription;

  SubscriptionUpdatesBloc() : super(const SubscriptionUpdatesInitial()) {
    on<SubscriptionUpdatesCheck>(_onCheck);
    on<SubscriptionUpdatesCleared>(_onCleared);

    // Listen to TagsBloc and auto-trigger check when tags become available
    _tagsSubscription = I<TagsBloc>().stream.listen((state) {
      if (state is EntitiesLoadSuccess<TagEntity>) {
        _log.fine('TagsBloc loaded, triggering auto-check');
        add(const SubscriptionUpdatesCheck());
      }
    });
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

    // Get subscriptions from TagsBloc
    final tagsState = I<TagsBloc>().state;
    if (tagsState is! EntitiesLoadSuccess<TagEntity>) {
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
      // Use PlatformChannelGuard for ANR prevention
      // Works for BOTH AccessLocal and AccessRemote (public API)
      // Works on ALL platforms (web + mobile)
      final flags = await PlatformChannelGuard.execute<Map<int, bool>>(
        'subscription.checkAllForUpdates',
        () async =>
            await I<SubscriptionService>().checkAllForUpdates(subscriptions),
        timeout: const Duration(seconds: 10),
        fallbackValue: {},
      );

      if (flags != null && flags.isNotEmpty) {
        final totalUpdates = flags.values.where((hasUpdate) => hasUpdate).length;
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

  @override
  Future<void> close() {
    _tagsSubscription.cancel();
    return super.close();
  }
}
