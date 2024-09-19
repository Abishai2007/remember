part of 'user_bloc.dart';

abstract class UserState extends Equatable {
  final Map<String, String> credentials;

  const UserState([this.credentials = const {}]);

  @override
  List<Object?> get props => [];
}

class UserStart extends UserState {
  const UserStart();
}

class UserInProgress extends UserState {
  const UserInProgress();
}

abstract class UserFeedback extends UserState {
  final Map<String, List<String?>> messages;

  const UserFeedback(this.messages, super.credentials);

  @override
  List<Object?> get props => [messages];

  @override
  String toString() {
    return 'UserFeedback { messages: $messages }';
  }
}

class UserInfo extends UserState {
  final String title;
  final String message;

  const UserInfo(this.title, this.message, super.credentials);

  @override
  List<Object?> get props => [title, message];

  @override
  String toString() {
    return 'UserInfo { title: $title, message: $message }';
  }
}

class ForgotPasswordFeedback extends UserFeedback {
  const ForgotPasswordFeedback(super.messages, super.credentials);
}

class SignUpFeedback extends UserFeedback {
  const SignUpFeedback(super.messages, super.credentials);
}

class LogInFeedback extends UserFeedback {
  const LogInFeedback(super.messages, super.credentials);
}

class LoginSuccess extends UserState {
  final Granted granted;

  const LoginSuccess(this.granted);

  @override
  List<Object?> get props => [granted];

  @override
  String toString() {
    return 'LoginSuccess { granted: $granted }';
  }
}
