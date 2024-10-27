part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInProgress extends AuthState {
  const AuthInProgress();
}

class NoAuth extends AuthState {
  const NoAuth();
}

class Access extends AuthState {
  final String accessToken;
  final String refreshToken;

  const Access({required this.accessToken, required this.refreshToken});

  @override
  // ignore accessToken to prevent account reloading in AccountsBloc()
  List<Object?> get props => [refreshToken];

  @override
  String toString() {
    return 'Access { accessToken: $accessToken, refreshToken: $refreshToken }';
  }
}
