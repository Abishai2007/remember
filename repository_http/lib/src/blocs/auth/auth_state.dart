import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';


abstract class AuthState extends Equatable {
  const AuthState();
}


class NoAuth extends AuthState {

  NoAuth();

  @override
  List<Object> get props => [];

  @override
  String toString() {
    return 'NoAuth {}';
  }
}


class LoginFailure extends AuthState {
  final String errorMessage;

  LoginFailure(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];

  @override
  String toString() {
    return 'LoginFailure { errorMessage: $errorMessage }';
  }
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


