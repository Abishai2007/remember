import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {

  UserBloc() : super(const UserStart()) {
    on<UserEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (UserState result) => result),
        transformer: sequential());
  }

  Stream<UserState> mapEventToState(UserEvent event) async* {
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


  Stream<UserState> mapPasswordForgottenToState(
      PasswordForgotten event) async* {
    yield const UserInProgress();
    yield await di<UserService>().forgotPassword(email: event.email);
  }

  Stream<UserState> mapLoggedInToState(LoggedIn event) async* {
    yield const UserInProgress();
    UserState result =
      await di<UserService>().login(email: event.email, password: event.password);
    /*if (result is LoginSuccess) {
      _authBloc.add(result.granted);
    }*/ // todo: listener in AuthBloc
    yield result;
  }

  Stream<UserState> mapRegisteredToState(SignedUp event) async* {
    yield const UserInProgress();
    yield await di<UserService>().register(email: event.email, password: event.password);
  }

  Stream<UserState> mapActivatedToState(Activated event) async* {
    final state = this.state;
    yield UserInfo(L10n.current.t8('User.register.success.title'),
        L10n.current.t8('User.register.success.summary'),
        state is UserFeedback ? state.credentials : {});
  }

  Stream<UserState> mapActivateFailedToState(ActivateFailed event) async* {
    final state = this.state;
    yield UserInfo(L10n.current.t8('User.register.error.title'),
        L10n.current.t8('User.register.error.summary'),
        state is UserFeedback ? state.credentials : {});
  }

  /*Stream<UserState> mapAccountAttachedToState(Authenticated event) async* {
    yield const UserInProgress();
    yield await _service.register(email: event.email, password: event.password);
  }*/

}
