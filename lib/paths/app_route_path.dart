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


class ResetPasswordPath extends AppRoutePath {
  static const String name = 'reset-password';
  final String uidb64;
  final String token;

  ResetPasswordPath({required this.uidb64, required this.token}) : super();

  ResetPasswordPath.fromUri(Uri uri)
      : uidb64 = uri.queryParameters['uidb64']!,
        token = uri.queryParameters['token']!;

  static bool matches(Uri uri) =>
      uri.pathSegments.length == 1 &&
          uri.pathSegments[0] == name &&
          uri.queryParameters['uidb64'] != null &&
          uri.queryParameters['token'] != null;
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

class ScoresPath extends AppRoutePath {}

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
