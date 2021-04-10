import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';


abstract class AuthState extends Equatable {

  const AuthState();

  @override
  List<Object> get props => [];
}


class NoAuth extends AuthState {}


abstract class AuthMessageState extends AuthState {
  final String message;

  const AuthMessageState(this.message);

  @override
  List<Object> get props => [message];

  @override
  String toString() {
    return 'AuthMessageState { message: $message }';
  }
}


class RegisterFailure extends AuthMessageState {
  RegisterFailure(String message) : super(message);
}

class LoginFailure extends AuthMessageState {
  LoginFailure(String message) : super(message);
}

class RegisterSuccess extends AuthMessageState {
  RegisterSuccess(String message) : super(message);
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


