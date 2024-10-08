part of 'start_bloc.dart';

abstract class StartState extends Equatable {
  final Map<String, String> credentials;

  const StartState([this.credentials = const {}]);

  @override
  List<Object?> get props => [];
}

class UserStart extends StartState {
  const UserStart();
}

class StartInProgress extends StartState {
  const StartInProgress();
}

abstract class UserFeedback extends StartState {
  final Map<String, List<String?>> messages;

  const UserFeedback(this.messages, super.credentials);

  @override
  List<Object?> get props => [messages];

  @override
  String toString() {
    return 'UserFeedback { messages: $messages }';
  }
}

class UserInfo extends StartState {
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

class LogInSuccess extends StartState {
  final Granted granted;

  const LogInSuccess(this.granted);

  @override
  List<Object?> get props => [granted];

  @override
  String toString() {
    return 'LoginSuccess { granted: $granted }';
  }
}
