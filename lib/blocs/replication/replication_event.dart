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
  final bool all;

  const ReplicationStarted({this.all = false});

  @override
  List<Object> get props => [all];

  @override
  String toString() => 'ReplicationStarted { all: $all }';
}

class ReplicationPolled extends ReplicationEvent {
  const ReplicationPolled();
}
