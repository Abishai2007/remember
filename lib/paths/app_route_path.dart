import 'package:equatable/equatable.dart';

import '../models/models.dart';

class InvalidPathException implements Exception {
  final String message;
  InvalidPathException(this.message);

  @override
  String toString() => 'InvalidPathException: $message';
}

abstract class AppRoutePath extends Equatable {
  static final String name = '';
  
  @override
  List<Object?> get props => [];
  
  String get segment => '';
  String get path => '';

  @override
  String toString() => 'AppRoutePath';
}

abstract class ChildPath {
  AppRoutePath get parent;
}

class AuthPath extends AppRoutePath {

  @override
  String toString() => 'AuthPath';
}

class SettingsPath extends AppRoutePath {}

class AccountCreatePath extends SettingsPath {}

class AccountEditPath extends SettingsPath {
  final int id;

  AccountEditPath(this.id);

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'AccountEditPath { id: $id }';
}

class AccountBinPath extends AppRoutePath {}



enum HomeActivity { add, edit, study }

class VerseBinPath extends AppRoutePath {}

class ResetPasswordPath extends AppRoutePath {
  String uidb64;
  String token;

  ResetPasswordPath({required this.uidb64, required this.token});

  @override
  List<Object?> get props => [uidb64, token];

  @override
  String toString() => 'ResetPasswordPath { uidb64: $uidb64, token: $token }';
}

class ScoresPath extends AppRoutePath {}

class StartPath extends AppRoutePath {}

class StylesPath extends AppRoutePath {}

enum TagActivity { bin }

class TagsPath extends AppRoutePath {
  final TagActivity? activity; // e.g. 'bin'

  TagsPath({this.activity});

  @override
  List<Object?> get props => [activity];

  @override
  String toString() => 'TagsPath { activity: $activity }';
}
