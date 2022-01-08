import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../repository.dart';


class ResetPasswordBloc extends Bloc<PasswordSubmitted, ResetPasswordState> {
  final PasswordService service;
  final String uidb64;
  final String token;

  ResetPasswordState same(ResetPasswordState result) => result;

  ResetPasswordBloc(
      {required this.service, required this.uidb64, required this.token})
      : super(InitialResetPasswordState()) {
    registerEvents();
  }

  void registerEvents() {
    on<PasswordSubmitted>((event, emit) =>
        emit.forEach(mapPasswordSubmittedToState(event), onData: same));
  }

  Stream<ResetPasswordState> mapPasswordSubmittedToState(
      PasswordSubmitted event) async* {
    yield ResetPasswordInProgress(password: event.password);
    yield await service.submitPassword(
        password: event.password, uidb64: uidb64, token: token);
  }
}
