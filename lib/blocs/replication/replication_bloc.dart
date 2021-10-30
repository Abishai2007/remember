
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/replication_service.dart';

part 'replication_event.dart';
part 'replication_state.dart';

class ReplicationBloc extends Bloc<ReplicationEvent, ReplicationState> {

  ReplicationBloc() : super(ReplicationInitial()) {
    on<ReplicationQueued>(_onQueued);
    on<ReplicationPolled>(_onPolled);
    on<ReplicationStarted>(_onStarted);
  }

  void _onQueued(
      ReplicationQueued event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().send();
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationDirty());
    }
  }

  void _onPolled(
      ReplicationPolled event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().receive();
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationDirty());
    }
  }

  void _onStarted(
      ReplicationStarted event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().replicate(all: event.all);
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationFailure(e.messages));
    }
  }
}
