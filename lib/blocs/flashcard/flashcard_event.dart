import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:remem_me/models/models.dart';

abstract class FlashcardEvent extends Equatable {
  const FlashcardEvent();

  @override
  List<Object?> get props => [];
}

class FlashcardCancelled extends FlashcardEvent {}

class FlipStarted extends FlashcardEvent {}

class FlipEnded extends FlashcardEvent {}

class FlipReset extends FlashcardEvent {}

class FlashcardHinted extends FlashcardEvent {}

class FlashcardStudied extends FlashcardEvent {}

class LineRevealed extends FlashcardEvent {
  final int? lines;

  const LineRevealed({this.lines});
}

class FlashcardVerseUpdated extends FlashcardEvent {
  final Verse verse;

  const FlashcardVerseUpdated(this.verse);

  @override
  List<Object?> get props => [verse];

  @override
  String toString() => 'FlashcardVerseUpdated { verse: $verse }';
}

class FlashcardInitiated extends FlashcardEvent {
  final int id;

  const FlashcardInitiated(this.id);

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'SingleFlashcardInitiated { id: $id }';
}

class FlashcardLoaded extends FlashcardEvent {
  final List<Verse> verses;
  final VerseBox? box;
  final bool single;
  final bool inverse;
  final bool reverse;
  final int index;

  FlashcardLoaded(
      {required this.verses,
      this.box = VerseBox.ALL,
      this.single = false,  // todo: single is always false. Can be removed
      required this.inverse,
      this.reverse = false,
      this.index = 0}) {
    debugPrint('FlashcardLoaded');
    debugPrintStack();
  }

  @override
  List<Object?> get props => [verses, box, single, inverse, reverse, index];

  @override
  String toString() => 'FlashcardLoaded { verses: ${verses.length}, box: $box, '
      'single: $single, inverse: $inverse, reverse: $reverse, index: $index }';
}

class FlashcardAction extends FlashcardEvent {
  final VerseAction action;

  const FlashcardAction(this.action);

  @override
  List<Object?> get props => [action];
}
