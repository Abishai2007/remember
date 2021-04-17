import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:repository_hive/repository_hive.dart';

import '../../../repository_http.dart';
import 'legacy.dart';

class LegacyBloc extends Bloc<AuthEvent, AuthState> {
  LegacyService service;

  LegacyBloc() : super(NoAuth()) {
    service = LegacyService(this);
  }

  @override
  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    if (event is AccountAttached) {
      yield* mapAccountAttachedToState(event);
    }
  }

  Stream<AuthState> mapAccountAttachedToState(AccountAttached event) async* {
    yield NoAuth();
    yield await service.attachAccount(name: event.name, password: event.password);
  }
}
