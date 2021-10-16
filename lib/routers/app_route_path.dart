import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class AppRoutePath extends Equatable {

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'AppRoutePath';
}

class AccountCreatePath extends AppRoutePath {}

class AccountEditPath extends AppRoutePath {
  final String id;

  AccountEditPath(this.id);

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'AccountEditPath { id: $id }';
}
class AccountBinPath extends AppRoutePath {}

class CollectionsPath extends AppRoutePath {
  final String? id;
  final String? activity;

  CollectionsPath({this.id, this.activity});

  @override
  List<Object?> get props => [id, activity];

  @override
  String toString() => 'CollectionsPath { id: $id, activity: $activity }';
}

class HomePath extends AppRoutePath {
  final String? id;
  final String? activity;

  HomePath({this.id, this.activity});

  @override
  List<Object?> get props => [id, activity];

  @override
  String toString() => 'HomePath { verse: $id, activity: $activity }';
}

class VerseBinPath extends AppRoutePath {}

class RegisterSuccessPath extends AppRoutePath {
}

class RegisterErrorPath extends AppRoutePath {
}

class ResetPasswordPath extends AppRoutePath {
  String uidb64;
  String token;

  ResetPasswordPath({required this.uidb64, required this.token});

  @override
  List<Object?> get props => [uidb64, token];

  @override
  String toString() => 'ResetPasswordPath { uidb64: $uidb64, token: $token }';
}

class ScoresPath extends AppRoutePath {
}

class StartPath extends AppRoutePath {
}

class TagsPath extends AppRoutePath {
  final String? activity;  // e.g. 'bin'

  TagsPath({this.activity});

  @override
  List<Object?> get props => [activity];

  @override
  String toString() => 'TagsPath { activity: $activity }';
}
