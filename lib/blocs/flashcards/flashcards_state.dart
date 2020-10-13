import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class FlashcardsState extends Equatable {
  const FlashcardsState();

  @override
  List<Object> get props => [];
}

class FlashcardsLoadInProgress extends FlashcardsState {}
class FlashcardsFinished extends FlashcardsState {}

abstract class FlashcardRun extends FlashcardsState {
  final Verse verse;

  const FlashcardRun({@required this.verse});
}


class SingleFlashcardRun extends FlashcardRun {
  final Box box;

  const SingleFlashcardRun({
    verse,
    this.box,
  }):super(verse: verse);

  @override
  List<Object> get props => [verse, box];

  @override
  String toString() {
    return 'SingleFlashcardRun { verse: $verse, box: $box }';
  }
}


class MultiFlashcardRun extends FlashcardRun {
  final List<Verse> verses;
  final Box box;
  final int index;

  const MultiFlashcardRun({
    @required this.verses,
    @required this.box,
    this.index = 0,
  });

  @override
  Verse get verse => verses[index];

  @override
  List<Object> get props => [verses, box, index];

  @override
  String toString() {
    return 'MultiFlashcardRun { verses: ${verses.length}, box: $box, index: $index }';
  }
}
