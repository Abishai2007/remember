part of 'subscription_updates_bloc.dart';

/// Events for SubscriptionUpdatesBloc
abstract class SubscriptionUpdatesEvent extends Equatable {
  const SubscriptionUpdatesEvent();

  @override
  List<Object?> get props => [];
}

/// Trigger a check for subscription updates
class SubscriptionUpdatesCheck extends SubscriptionUpdatesEvent {
  const SubscriptionUpdatesCheck();
}

/// Clear the subscription updates state
class SubscriptionUpdatesCleared extends SubscriptionUpdatesEvent {
  const SubscriptionUpdatesCleared();
}

/// Clear the update flag for a specific tag (after successful sync)
class SubscriptionUpdatesClearedForTag extends SubscriptionUpdatesEvent {
  final int tagId;

  const SubscriptionUpdatesClearedForTag(this.tagId);

  @override
  List<Object?> get props => [tagId];
}
