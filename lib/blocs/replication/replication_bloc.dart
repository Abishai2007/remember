
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:repository/repository.dart';

part 'replication_event.dart';
part 'replication_state.dart';

class ReplicationBloc extends Bloc<ReplicationEvent, ReplicationState> {

  ReplicationBloc() : super(ReplicationInitial()) {
    on<RplQueued>(_onQueued);
    on<RplPolled>(_onPolled);
    on<RplStarted>(_onStarted);
    on<RplLoggedOut>(_onLoggedOut);
  }

  void _onQueued(
      RplQueued event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().send();
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationFailure(e.messages));
    }
  }

  void _onPolled(
      RplPolled event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().receive(all: event.all);
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationFailure(e.messages));
    }
  }

  void _onStarted(
      RplStarted event, Emitter<ReplicationState> emit) async {
      if(inject.get<Settings>().hasNewDbVersion) {
        return _onLoggedOut(RplLoggedOut(), emit);
      }
    try {
      emit(ReplicationInProgress());
      await ReplicationService().replicate(all: event.all);
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationFailure(e.messages));
    }
  }

  void _onLoggedOut(
      RplLoggedOut event, Emitter<ReplicationState> emit) async {
    try {
      emit(ReplicationInProgress());
      await ReplicationService().send();
      await ReplicationService().clearLocalStorage();
      emit(ReplicationSuccess());
    } on MessageException catch (e) {
      print(e.messages['messages']!.join('/n'));
      emit(ReplicationFailure(e.messages));
    } finally {
      inject.get<AuthBloc>().add(LoggedOut());
    }
  }
}
