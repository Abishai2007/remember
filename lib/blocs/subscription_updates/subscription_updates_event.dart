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
