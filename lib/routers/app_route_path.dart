import 'package:equatable/equatable.dart';

abstract class AppRoutePath extends Equatable {

  @override
  List<Object?> get props => [];

  @override
  String toString() => 'AppRoutePath';
}

class AccountPath extends AppRoutePath {
}

class CollectionsPath extends AppRoutePath {
  final int? id;

  CollectionsPath({this.id});

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'CollectionsPath { id: $id }';
}

class HomePath extends AppRoutePath {
  final int? id;
  final String? activity;

  HomePath({this.id, this.activity});

  @override
  List<Object?> get props => [id, activity];

  @override
  String toString() => 'HomePath { id: $id, activity: $activity }';
}

class TagsPath extends AppRoutePath {
}

class ScoresPath extends AppRoutePath {
}

class StartPath extends AppRoutePath {
}

class RegisterSuccessPath extends AppRoutePath {
}

class RegisterErrorPath extends AppRoutePath {
}

class ResetPasswordPath extends AppRoutePath {
}
