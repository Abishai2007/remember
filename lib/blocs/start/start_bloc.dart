import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:repository/repository.dart';

import '../../services/start_service.dart';

part 'start_event.dart';
part 'start_state.dart';

class StartBloc extends Bloc<StartEvent, StartState> {

  StartBloc() : super(const StartInitialState()) {
    on<StartEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (StartState result) => result),
        transformer: sequential());
    I<AuthBloc>().stream.where((auth) => auth is Access).listen((auth) {
      final nav = I<NavigationCubit>();
      final path = nav.state;
      if(path is StartBasePath) nav.go(path.redirectTo);
    });

  }

  Stream<StartState> mapEventToState(StartEvent event) async* {
    if (event is PasswordForgotten) {
      yield* mapPasswordForgottenToState(event);
    } else if (event is LoggedIn) {
      yield* mapLoggedInToState(event);
    } else if (event is SignedUp) {
      yield* mapRegisteredToState(event);
    } else if (event is Activated) {
      yield* mapActivatedToState(event);
    } else if (event is ActivateFailed) {
      yield* mapActivateFailedToState(event);
    }
  }

  Stream<StartState> mapPasswordForgottenToState(
      PasswordForgotten event) async* {
    yield const StartInProgress();
    yield await I<StartService>().forgotPassword(email: event.email);
  }

  Stream<StartState> mapLoggedInToState(LoggedIn event) async* {
    yield const StartInProgress();
    StartState result =
      await I<StartService>().login(email: event.email, password: event.password);
    if (result is LogInSuccess) {
      I<AuthBloc>().add(result.granted);
    }
    yield result;
  }

  Stream<StartState> mapRegisteredToState(SignedUp event) async* {
    yield const StartInProgress();
    yield await I<StartService>().register(email: event.email, password: event.password);
  }

  Stream<StartState> mapRedirectedToState(Redirected event) async* {
    yield const StartInProgress();
  }

  Stream<StartState> mapActivatedToState(Activated event) async* {
    final state = this.state;
    yield StartInfo(L10n.current.t8('User.register.success.title'),
        L10n.current.t8('User.register.success.summary'),
        state is StartFeedback ? state.credentials : {});
  }

  Stream<StartState> mapActivateFailedToState(ActivateFailed event) async* {
    final state = this.state;
    yield StartInfo(L10n.current.t8('User.register.error.title'),
        L10n.current.t8('User.register.error.summary'),
        state is StartFeedback ? state.credentials : {});
  }

  /*Stream<UserState> mapAccountAttachedToState(Authenticated event) async* {
    yield const UserInProgress();
    yield await _service.register(email: event.email, password: event.password);
  }*/

}
