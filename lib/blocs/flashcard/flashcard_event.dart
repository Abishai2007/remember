import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/verse_action.dart';
import 'package:repository_core/repository_core.dart';


abstract class FlashcardEvent extends Equatable {
  const FlashcardEvent();

  @override
  List<Object> get props => [];
}

abstract class FlashcardFlippedEvent extends FlashcardEvent {
  final int revealing;

  FlashcardFlippedEvent(this.revealing);

  @override
  List<Object> get props => [revealing];
}
class FlashcardFlippedInProgress extends FlashcardFlippedEvent {
  FlashcardFlippedInProgress(int revealing) : super(revealing);
}

class FlashcardFlippedSuccess extends FlashcardFlippedEvent {
  FlashcardFlippedSuccess(int revealing) : super(revealing);
}

class FlashcardResetSuccess extends FlashcardEvent {}
class FlashcardRevealed extends FlashcardEvent {}

class FlashcardVerseUpdated extends FlashcardEvent {
  final Verse verse;

  FlashcardVerseUpdated(this.verse);
}


class SingleFlashcardLoaded extends FlashcardEvent {
  final Verse verse;
  final Box box;
  final bool inverse;

  const SingleFlashcardLoaded({@required this.verse, @required this.box, @required this.inverse});

  @override
  List<Object> get props => [verse, box, inverse];

  @override
  String toString() => 'SingleLoaded { verse: $verse, box: $box, inverse: $inverse }';
}


class MultiFlashcardLoaded extends FlashcardEvent {
  final List<Verse> verses;
  final Box box;
  final bool inverse;
  final int index;

  const MultiFlashcardLoaded({@required this.verses, @required this.box,  @required this.inverse, this.index = 0});

  @override
  List<Object> get props => [verses, box, index];

  @override
  String toString() => 'SingleLoaded { verses: ${verses.length}, box: $box, inverse: $inverse, index: $index }';
}


class FlashcardAction extends FlashcardEvent {
  final VerseAction action;

  FlashcardAction(this.action);

  @override
  List<Object> get props => [action];
}

