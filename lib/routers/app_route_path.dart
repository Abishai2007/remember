import 'package:equatable/equatable.dart';

import '../models/models.dart';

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

enum CollectionActivity { imported, publish, flashcard, study }

class CollectionsPath extends AppRoutePath {
  final int? id;
  final CollectionActivity? activity;
  final int? verseId;

  CollectionsPath({this.id, this.activity, this.verseId});

  @override
  List<Object?> get props => [id, activity, verseId];

  @override
  String toString() =>
      'CollectionsPath { id: $id, activity: $activity, verseId: $verseId }';
}

enum HomeActivity { add, edit, study }

class HomePath extends AppRoutePath {
  final VerseBox box;
  final HomeActivity? activity;
  final String? data;

  HomePath(this.box, {this.activity, this.data});

  @override
  List<Object?> get props => [box, activity, data];

  HomePath copyWith({
    VerseBox? box,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    return HomePath(
      box ?? this.box,
      activity:
          nullValues.contains('activity') ? null : activity ?? this.activity,
      data: nullValues.contains('data') ? null : data ?? this.data,
    );
  }

  @override
  String toString() => 'HomePath { box: $box, activity: $activity, data: $data }';
}

class HomeFlashcardPath extends HomePath {
  final int id;
  final bool isLaunch;

  HomeFlashcardPath(super.box,
      {required this.id, this.isLaunch = false, super.activity, super.data});

  @override
  List<Object?> get props => super.props + [id, isLaunch];

  @override
  HomeFlashcardPath copyWith({
    VerseBox? box,
    int? id,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    return HomeFlashcardPath(
      box ?? this.box,
      id: id ?? this.id,
      isLaunch: false,
      activity:
          nullValues.contains('activity') ? null : activity ?? this.activity,
      data: nullValues.contains('data') ? null : data ?? this.data,
    );
  }

  @override
  String toString() =>
      'FlashcardPath { box: $box, id: $id, isLaunch: $isLaunch, activity: $activity, data: $data }';
}

class VerseBinPath extends AppRoutePath {}

class RegisterSuccessPath extends AppRoutePath {}

class RegisterErrorPath extends AppRoutePath {}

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

class SettingsPath extends AppRoutePath {}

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
