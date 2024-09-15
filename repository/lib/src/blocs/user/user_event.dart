part of 'user_bloc.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}


class PasswordForgotten extends UserEvent {
  final String email;

  const PasswordForgotten({required this.email});

  @override
  List<Object?> get props => [email];

  @override
  String toString() => 'PasswordForgotten { email: $email }';
}


abstract class Authenticated extends UserEvent {
  final String email;
  final String password;

  const Authenticated({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];

  @override
  String toString() => 'Authenticated { email: $email, password: $password }';
}


class SignedUp extends Authenticated {
  const SignedUp({required super.email, required super.password});
}

class Activated extends UserEvent {
  const Activated();
}
class ActivateFailed extends UserEvent {
  const ActivateFailed();
}

class LoggedIn extends Authenticated {
  const LoggedIn({required super.email, required super.password});
}

class LoggedOut extends UserEvent {}
