import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
}


class AuthLoadedFromSettings extends AuthEvent {

  const AuthLoadedFromSettings();

  @override
  List<Object> get props => [];

  @override
  String toString() => 'AuthLoadedFromSettings {}';
}


class AuthTokenRefreshed extends AuthEvent {
  final String accessToken;

  const AuthTokenRefreshed(this.accessToken);

  @override
  List<Object> get props => [accessToken];

  @override
  String toString() => 'AuthTokenRefreshed { authToken: $accessToken }';
}


class LoggedIn extends AuthEvent {
  final String email;
  final String password;

  const LoggedIn({@required this.email, @required this.password});

  @override
  List<Object> get props => [email, password];

  @override
  String toString() => 'LoggedIn { username: $email, password: $password }';
}


class LoggedOut extends AuthEvent {

  const LoggedOut();

  @override
  List<Object> get props => [];

  @override
  String toString() => 'LoggedOut {}';
}
