import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';


abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}


class NoAuth extends AuthState {}


class AuthFailure extends AuthState {
  final String errorMessage;

  AuthFailure(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];

  @override
  String toString() {
    return 'LoginFailure { errorMessage: $errorMessage }';
  }
}

class LoginFailure extends AuthFailure {
  LoginFailure(String errorMessage) : super(errorMessage);
}

class RegisterFailure extends AuthFailure {
  RegisterFailure(String errorMessage) : super(errorMessage);
}


class LoginSuccess extends AuthState {
  final String accessToken;
  final String refreshToken;

  LoginSuccess({@required this.accessToken, @required this.refreshToken});

  @override
  List<Object> get props => [accessToken, refreshToken];

  @override
  String toString() {
    return 'LoginSuccess { accessToken: $accessToken, refreshToken: $refreshToken }';
  }
}


