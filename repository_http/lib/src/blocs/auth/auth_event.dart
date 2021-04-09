import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:repository_http/repository_http.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}


class AuthLoadedFromSettings extends AuthEvent {}


class AuthTokenRefreshed extends AuthEvent {
  final String accessToken;

  const AuthTokenRefreshed(this.accessToken);

  @override
  List<Object> get props => [accessToken];

  @override
  String toString() => 'AuthTokenRefreshed { authToken: $accessToken }';
}


class Authenticated extends AuthEvent {
  final AuthProcedure procedure;
  final String email;
  final String password;

  const Authenticated({@required this.procedure, @required this.email, @required this.password});

  @override
  List<Object> get props => [procedure, email, password];

  @override
  String toString() => 'Authenticated { procedure: $procedure, username: $email, password: $password }';
}


class LoggedOut extends AuthEvent {}
