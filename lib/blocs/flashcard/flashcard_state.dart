import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class FlashcardState extends Equatable {
  const FlashcardState();

  @override
  List<Object> get props => [];
}

class FlashcardLoadInProgress extends FlashcardState {}
class FlashcardFinished extends FlashcardState {}

abstract class FlashcardRun extends FlashcardState {
  final Verse verse;
  final Box box;

  const FlashcardRun({@required this.verse, @required this.box});
}


class SingleFlashcardRun extends FlashcardRun {

  const SingleFlashcardRun({
    @required verse,
    @required box,
  }) : super(verse: verse, box: box);

  @override
  List<Object> get props => [verse, box];

  @override
  String toString() {
    return 'SingleFlashcardRun { verse: $verse, box: $box }';
  }
}


class MultiFlashcardRun extends FlashcardRun {
  final List<Verse> verses;
  final int index;


  const MultiFlashcardRun({
    @required this.verses,
    @required box,
    this.index = 0,
  }):super(verse: null, box: box);

  @override
  Verse get verse => verses[index];

  @override
  List<Object> get props => [verses, box, index];

  MultiFlashcardRun copyWith({
    List<Verse> verses,
    Box box,
    int index,
  }) {
    return MultiFlashcardRun(
      verses: verses ?? this.verses,
      box: box ?? this.box,
      index: index ?? this.index,
    );
  }

  @override
  String toString() {
    return 'MultiFlashcardRun { verses: ${verses.length}, box: $box, index: $index }';
  }
}
