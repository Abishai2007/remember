import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class NoAuth extends AuthState {
  const NoAuth();
}

class AuthInProgress extends AuthState {
  const AuthInProgress();
}

abstract class AuthMessageState extends AuthState {
  final Map<String, List<String?>> messages;
  final Map<String, String> credentials;

  const AuthMessageState(this.messages, this.credentials);

  @override
  List<Object?> get props => [messages];

  @override
  String toString() {
    return 'AuthMessageState { messages: $messages }';
  }
}

class ForgotPasswordFailure extends AuthMessageState {
  const ForgotPasswordFailure(
      super.messages, super.credentials);
}

class RegisterFailure extends AuthMessageState {
  const RegisterFailure(
      super.messages, super.credentials);
}

class LoginFailure extends AuthMessageState {
  const LoginFailure(
      super.messages, super.credentials);
}

class ForgotPasswordSuccess extends AuthMessageState {
  const ForgotPasswordSuccess(
      super.messages, super.credentials);
}

class RegisterSuccess extends AuthMessageState {
  const RegisterSuccess(
      super.messages, super.credentials);
}

class LoginSuccess extends AuthState {
  final String accessToken;
  final String refreshToken;

  const LoginSuccess({required this.accessToken, required this.refreshToken});

  @override
  // ignore accessToken to prevent account reloading in AccountsBloc()
  List<Object?> get props => [refreshToken];

  @override
  String toString() {
    return 'LoginSuccess { accessToken: $accessToken, refreshToken: $refreshToken }';
  }
}
