import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:repository_hive/repository_hive.dart';

import '../../../repository_http.dart';
import 'auth.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthService service;

  AuthBloc() : super(NoAuth()) {
    service = AuthService(this);
  }


  @override
  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    if (event is AuthLoadedFromSettings) {
      yield* mapAuthLoadedFromSettingsToState();
    } else if (event is Authenticated) {
      yield* mapAuthenticatedToState(event);
    } else if (event is LoggedOut) {
      yield* mapLoggedOutToState();
    } else if (event is AuthTokenRefreshed) {
      yield* mapAuthTokenRefreshedToState(event);
    }
  }


  Stream<AuthState> mapAuthLoadedFromSettingsToState() async* {
    var accessToken = await Settings().load(Settings.ACCESS_TOKEN);
    if (accessToken != null) {
      var refreshToken = await Settings().load(Settings.REFRESH_TOKEN);
      yield AuthSuccess(accessToken: accessToken, refreshToken: refreshToken);
    } else {
      yield NoAuth();
    }
  }


  Stream<AuthState> mapAuthenticatedToState(Authenticated event) async* {
    yield NoAuth();
    AuthState result = await service.authenticate(procedure: event.procedure, email: event.email, password: event.password);
    if (result is AuthSuccess) {
      Settings().save(Settings.ACCESS_TOKEN, result.accessToken);
      Settings().save(Settings.REFRESH_TOKEN, result.refreshToken);
    }
    yield result;
  }


  Stream<AuthState> mapAuthTokenRefreshedToState(
      AuthTokenRefreshed event) async* {
    Settings().save(Settings.ACCESS_TOKEN, event.accessToken);
    yield AuthSuccess(
        accessToken: event.accessToken,
        refreshToken: (state as AuthSuccess).refreshToken);
  }


  Stream<AuthState> mapLoggedOutToState() async* {
    Settings().save(Settings.ACCESS_TOKEN, null);
    Settings().save(Settings.REFRESH_TOKEN, null);
    yield NoAuth();
  }
}
