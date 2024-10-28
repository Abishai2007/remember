part of 'start_bloc.dart';

abstract class StartState extends Equatable {
  final Map<String, String> credentials;

  const StartState([this.credentials = const {}]);

  @override
  List<Object?> get props => [credentials];
}

class StartInitialState extends StartState {
  const StartInitialState([super.credentials]);
}

class StartInProgress extends StartState {
  const StartInProgress();
}

abstract class StartFeedback extends StartState {
  final Map<String, List<String?>> messages;

  const StartFeedback(this.messages, super.credentials);

  @override
  List<Object?> get props => super.props + [messages];

  @override
  String toString() {
    return 'StartFeedback { messages: $messages, credentials: $credentials }';
  }
}

class StartInfo extends StartState {
  final String title;
  final String message;

  const StartInfo(this.title, this.message, super.credentials);

  @override
  List<Object?> get props => super.props + [title, message];

  @override
  String toString() {
    return 'StartInfo { title: $title, message: $message, credentials: $credentials }';
  }
}

class ForgotPasswordFeedback extends StartFeedback {
  const ForgotPasswordFeedback(super.messages, super.credentials);
}

class SignUpFeedback extends StartFeedback {
  const SignUpFeedback(super.messages, super.credentials);
}

class LogInFeedback extends StartFeedback {
  const LogInFeedback(super.messages, super.credentials);
}

class LogInSuccess extends StartState {
  final Granted granted;

  const LogInSuccess(this.granted);

  @override
  List<Object?> get props => super.props + [granted];

  @override
  String toString() {
    return 'LogInSuccess { granted: $granted, credentials: $credentials }';
  }
}
