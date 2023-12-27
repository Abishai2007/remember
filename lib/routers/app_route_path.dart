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

enum ReviewMode { review, inverse, random }

class HomePath extends AppRoutePath {
  final VerseBox box;
  final int? id;
  final ReviewMode? reviewMode;
  final HomeActivity? activity;
  final String? data;

  HomePath(this.box, {this.id, this.reviewMode, this.activity, this.data});

  @override
  List<Object?> get props => [box, activity, data];

  @override
  /// ignores id changes in order to prevent rebuild of FlashcardScreen in HomeNavigator
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is HomePath &&
              box == other.box &&
              activity == other.activity &&
              data == other.data &&
              (id == null) == (other.id == null);
  HomePath copyWith({
    VerseBox? box,
    int? id,
    ReviewMode? reviewMode,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    return HomePath(
      box ?? this.box,
      id: nullValues.contains('id') ? null : id ?? this.id,
      reviewMode: nullValues.contains('reviewMode') ? null : reviewMode ?? this.reviewMode,
      activity: nullValues.contains('activity') ? null : activity ?? this.activity,
      data: nullValues.contains('data') ? null : data ?? this.data,
    );
  }

  @override
  String toString() =>
      'HomePath { box: $box, verse: $id, activity: $activity, data: $data, '
      'reviewMode: $reviewMode }';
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
