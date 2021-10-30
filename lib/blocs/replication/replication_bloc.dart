import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:remem_me/services/replication_service.dart';

part 'replication_event.dart';

part 'replication_state.dart';

class ReplicationBloc extends Bloc<ReplicationEvent, ReplicationState> {
  ReplicationBloc() : super(ReplicationInitial()) {
    on<ReplicationQueued>(_onQueued);
    on<ReplicationStarted>(_onStarted);
    on<ReplicationCompleted>(_onCompleted);
    on<ReplicationFailed>(_onFailed);
  }

  void _onQueued(
      ReplicationQueued event, Emitter<ReplicationState> emit) async {
    emit(ReplicationDirty());
    await ReplicationService().send();
  }

  void _onStarted(ReplicationStarted event, Emitter<ReplicationState> emit) {
    emit(ReplicationInProgress());
  }

  void _onCompleted(
      ReplicationCompleted event, Emitter<ReplicationState> emit) {
    emit(ReplicationSuccess());
  }

  void _onFailed(ReplicationFailed event, Emitter<ReplicationState> emit) {
    emit(ReplicationFailure('errorMessage'));
  }
}
