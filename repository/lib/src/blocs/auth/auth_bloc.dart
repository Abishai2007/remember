import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  late AuthService service;
  AuthState same(AuthState result) => result;

  AuthBloc() : super(NoAuth()) {
    registerEvents();
    service = AuthService(this);
  }

  void registerEvents() {
    on<AuthLoadedFromSettings>((event, emit) =>
        emit.forEach(mapAuthLoadedFromSettingsToState(), onData: same));
    on<LoggedIn>((event, emit) =>
        emit.forEach(mapLoggedInToState(event), onData: same));
    on<PasswordForgotten>((event, emit) =>
        emit.forEach(mapPasswordForgottenToState(event), onData: same));
    on<Registered>((event, emit) =>
        emit.forEach(mapRegisteredToState(event), onData: same));
    on<LoggedOut>((event, emit) =>
        emit.forEach(mapLoggedOutToState(), onData: same));
    on<AuthTokenRefreshed>((event, emit) =>
        emit.forEach(mapAuthTokenRefreshedToState(event), onData: same));
  }

  Stream<AuthState> mapAuthLoadedFromSettingsToState() async* {
    await Settings().init();
    var accessToken = Settings().get(Settings.ACCESS_TOKEN);
    if (accessToken != null) {
      var refreshToken = Settings().get(Settings.REFRESH_TOKEN);
      yield LoginSuccess(accessToken: accessToken, refreshToken: refreshToken);
    } else {
      yield NoAuth();
    }
  }

  Stream<AuthState> mapPasswordForgottenToState(PasswordForgotten event) async* {
    yield AuthInProgress();
    yield await service.forgotPassword(email: event.email);
  }

  Stream<AuthState> mapLoggedInToState(Authenticated event) async* {
    yield AuthInProgress();
    AuthState result =
        await service.login(email: event.email, password: event.password);
    if (result is LoginSuccess) {
      Settings().put(Settings.ACCESS_TOKEN, result.accessToken!);
      Settings().put(Settings.REFRESH_TOKEN, result.refreshToken!);
      Settings().put(Settings.USER_EMAIL, event.email);
    }
    yield result;
  }

  Stream<AuthState> mapRegisteredToState(Authenticated event) async* {
    yield AuthInProgress();
    yield await service.register(email: event.email, password: event.password);
  }

  Stream<AuthState> mapAccountAttachedToState(Authenticated event) async* {
    yield AuthInProgress();
    yield await service.register(email: event.email, password: event.password);
  }

  Stream<AuthState> mapAuthTokenRefreshedToState(
      AuthTokenRefreshed event) async* {
    Settings().put(Settings.ACCESS_TOKEN, event.accessToken!);
    Settings().put(Settings.REFRESH_TOKEN, event.refreshToken!);
    yield LoginSuccess(
        accessToken: event.accessToken,
        refreshToken: event.refreshToken);
  }

  Stream<AuthState> mapLoggedOutToState() async* {
    Settings().delete(Settings.ACCESS_TOKEN);
    Settings().delete(Settings.REFRESH_TOKEN);
    Settings().delete(Settings.USER_EMAIL);
    yield NoAuth();
  }
}
