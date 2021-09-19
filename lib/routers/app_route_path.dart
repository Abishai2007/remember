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
  final int id;

  AccountEditPath(this.id);

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'AccountEditPath { id: $id }';
}
class AccountBinPath extends AppRoutePath {}

class CollectionsPath extends AppRoutePath {
  final int? id;

  CollectionsPath({this.id});

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'CollectionsPath { id: $id }';
}

class DecksPath extends AppRoutePath {}

class HomePath extends AppRoutePath {
  final AccountEntity? account;
  final int? id;
  final String? activity;

  HomePath({this.id, this.activity, this.account});

  @override
  List<Object?> get props => [id, activity];

  @override
  String toString() => 'HomePath { verse: $id, activity: $activity, account: $account }';
}

class VerseBinPath extends AppRoutePath {}

class RegisterSuccessPath extends AppRoutePath {
}

class RegisterErrorPath extends AppRoutePath {
}

class ResetPasswordPath extends AppRoutePath {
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
