import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  late AuthService service;

  AuthBloc() : super(NoAuth()) {
    on<AuthEvent>(
            (event, emit) => emit.forEach(mapEventToState(event),
            onData: (AuthState result) => result),
        transformer: sequential());  // process events sequentially
    service = AuthService(this);
  }

  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    if (event is AuthLoadedFromSettings) {
      yield* mapAuthLoadedFromSettingsToState();
    } else if (event is LoggedIn) {
      yield* mapLoggedInToState(event);
    } else if (event is PasswordForgotten) {
      yield* mapPasswordForgottenToState(event);
    } else if (event is Registered) {
      yield* mapRegisteredToState(event);
    } else if (event is LoggedOut) {
      yield* mapLoggedOutToState();
    } else if (event is AuthTokenRefreshed) {
      yield* mapAuthTokenRefreshedToState(event);
    }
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
