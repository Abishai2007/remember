import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:repository_http/src/models/models.dart';


abstract class AuthState extends Equatable {

  const AuthState();

  @override
  List<Object> get props => [];
}


class NoAuth extends AuthState {}


class AuthFailure extends AuthState {
  final AuthProcedure procedure;
  final String errorMessage;

  const AuthFailure(this.procedure, this.errorMessage);

  @override
  List<Object> get props => [procedure, errorMessage];

  @override
  String toString() {
    return 'AuthFailure { procedure: $procedure, errorMessage: $errorMessage }';
  }
}


class AuthSuccess extends AuthState {
  final String accessToken;
  final String refreshToken;

  AuthSuccess({@required this.accessToken, @required this.refreshToken});

  @override
  List<Object> get props => [accessToken, refreshToken];

  @override
  String toString() {
    return 'LoginSuccess { accessToken: $accessToken, refreshToken: $refreshToken }';
  }
}


