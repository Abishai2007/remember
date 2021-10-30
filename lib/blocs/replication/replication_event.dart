part of 'replication_bloc.dart';

abstract class ReplicationEvent extends Equatable {
  const ReplicationEvent();

  @override
  List<Object> get props => [];
}

class ReplicationQueued extends ReplicationEvent {
  const ReplicationQueued();
}

class ReplicationStarted extends ReplicationEvent {
  const ReplicationStarted();
}

class ReplicationCompleted extends ReplicationEvent {
  const ReplicationCompleted();
}

class ReplicationFailed extends ReplicationEvent {
  const ReplicationFailed();
}