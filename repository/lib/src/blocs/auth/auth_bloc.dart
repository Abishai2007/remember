import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:logging/logging.dart';

import '../../../repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  static final _log = Logger('AuthBloc');
  late AuthService service;
  late Settings settings;

  AuthBloc() : super(const NoAuth()) {
    on<AuthEvent>(
            (event, emit) => emit.forEach(mapEventToState(event),
            onData: (AuthState result) => result),
        transformer: sequential());  // process events sequentially
    service = AuthService(this);
    settings = di<Settings>();
  }

  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    _log.fine('$runtimeType.mapEventToState $event');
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
    _log.fine('$runtimeType.mapAuthLoadedFromSettingsToState');
    var accessToken = di<Settings>().get(Settings.ACCESS_TOKEN);
    if (accessToken != null) {
      var refreshToken = settings.get(Settings.REFRESH_TOKEN)!;
      yield LoginSuccess(accessToken: accessToken, refreshToken: refreshToken);
    } else {
      yield const NoAuth();
    }
  }

  Stream<AuthState> mapPasswordForgottenToState(PasswordForgotten event) async* {
    yield const AuthInProgress();
    yield await service.forgotPassword(email: event.email);
  }

  Stream<AuthState> mapLoggedInToState(Authenticated event) async* {
    yield const AuthInProgress();
    AuthState result =
        await service.login(email: event.email, password: event.password);
    if (result is LoginSuccess) {
      settings.put(Settings.ACCESS_TOKEN, result.accessToken);
      settings.put(Settings.REFRESH_TOKEN, result.refreshToken);
      settings.put(Settings.USER_EMAIL, event.email);
      if(settings.hasNewDbVersion) settings.updateDbVersion();
    }
    yield result;
  }

  Stream<AuthState> mapRegisteredToState(Authenticated event) async* {
    yield const AuthInProgress();
    yield await service.register(email: event.email, password: event.password);
  }

  Stream<AuthState> mapAccountAttachedToState(Authenticated event) async* {
    yield const AuthInProgress();
    yield await service.register(email: event.email, password: event.password);
  }

  Stream<AuthState> mapAuthTokenRefreshedToState(
      AuthTokenRefreshed event) async* {
    settings.put(Settings.ACCESS_TOKEN, event.accessToken);
    settings.put(Settings.REFRESH_TOKEN, event.refreshToken);
    yield LoginSuccess(
        accessToken: event.accessToken,
        refreshToken: event.refreshToken);
  }

  Stream<AuthState> mapLoggedOutToState() async* {
    settings.delete(Settings.ACCESS_TOKEN);
    settings.delete(Settings.REFRESH_TOKEN);
    settings.delete(Settings.USER_EMAIL);
    yield const NoAuth();
  }
}
