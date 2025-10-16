part of 'subscription_updates_bloc.dart';

/// States for SubscriptionUpdatesBloc
abstract class SubscriptionUpdatesState extends Equatable {
  const SubscriptionUpdatesState();

  @override
  List<Object?> get props => [];
}

/// Initial state - no check performed yet
class SubscriptionUpdatesInitial extends SubscriptionUpdatesState {
  const SubscriptionUpdatesInitial();
}

/// Currently checking for updates
class SubscriptionUpdatesChecking extends SubscriptionUpdatesState {
  const SubscriptionUpdatesChecking();
}

/// Updates are available for one or more subscriptions
class SubscriptionUpdatesAvailable extends SubscriptionUpdatesState {
  final Map<int, bool> updateFlags;
  final int totalUpdates;

  const SubscriptionUpdatesAvailable(this.updateFlags, this.totalUpdates);

  @override
  List<Object?> get props => [updateFlags, totalUpdates];
}

/// No updates available
class SubscriptionUpdatesNone extends SubscriptionUpdatesState {
  const SubscriptionUpdatesNone();
}

/// Error occurred while checking for updates
class SubscriptionUpdatesError extends SubscriptionUpdatesState {
  final String message;

  const SubscriptionUpdatesError(this.message);

  @override
  List<Object?> get props => [message];
}
