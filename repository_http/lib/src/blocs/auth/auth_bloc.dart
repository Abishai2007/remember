import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../repository_http.dart';
import 'auth.dart';


class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(null) {
    service = AuthService(this);
  }
  AuthService service;

  @override
  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    if (event is AuthLoadedFromSettings) {
      yield* mapUserLoadedFromSettingsToState();
    } else if (event is LoggedIn) {
      yield* mapUserLoggedInToState(event);
    } else if (event is LoggedOut) {
      yield* mapUserLoggedOutToState();
    }
  }


  Stream<AuthState> mapUserLoadedFromSettingsToState() async* {

    yield LoginFailure('Login failed.');
  }


  Stream<AuthState> mapUserLoggedInToState(LoggedIn event) async* {
    yield LoginFailure('Login failed.');
  }


  Stream<AuthState> mapUserLoggedOutToState() async* {
    yield LoginFailure('Login failed.');
  }
}
