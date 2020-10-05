import 'package:equatable/equatable.dart';
import 'package:flutter_verses/models/models.dart';

abstract class VersesEvent extends Equatable {
  const VersesEvent();

  @override
  List<Object> get props => [];
}

class VersesLoaded extends VersesEvent {}

class VerseAdded extends VersesEvent {
  final Verse verse;

  const VerseAdded(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseAdded { verse: $verse }';
}

class VerseUpdated extends VersesEvent {
  final Verse verse;

  const VerseUpdated(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseUpdated { updatedVerse: $verse }';
}

class VerseDeleted extends VersesEvent {
  final Verse verse;

  const VerseDeleted(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseDeleted { verse: $verse }';
}

class ClearCompleted extends VersesEvent {}

class ToggleAll extends VersesEvent {}
