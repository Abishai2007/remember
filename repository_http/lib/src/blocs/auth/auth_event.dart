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
  final String username;
  final String password;

  const LoggedIn({@required this.username, @required this.password});

  @override
  List<Object> get props => [username, password];

  @override
  String toString() => 'LoggedIn { username: $username, password: $password }';
}


class LoggedOut extends AuthEvent {

  const LoggedOut();

  @override
  List<Object> get props => [];

  @override
  String toString() => 'LoggedOut {}';
}
