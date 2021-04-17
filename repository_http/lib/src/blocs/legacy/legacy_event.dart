import 'package:flutter/material.dart';
import 'package:repository_http/repository_http.dart';

abstract class AccountAttached extends AuthEvent {
  final String name;
  final String password;

  const AccountAttached({@required this.name, @required this.password});

  @override
  List<Object> get props => [name, password];

  @override
  String toString() =>
      'AccountAttached { username: $name, password: $password }';
}