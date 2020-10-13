import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class FlashcardsState extends Equatable {
  const FlashcardsState();

  @override
  List<Object> get props => [];
}

class FlashcardsLoadInProgress extends FlashcardsState {}
class FlashcardsFinished extends FlashcardsState {}


class SingleFlashcardRun extends FlashcardsState {
  final Verse verse;
  final Box box;

  const SingleFlashcardRun({
    this.verse,
    this.box,
  });

  @override
  List<Object> get props => [verse, box];

  @override
  String toString() {
    return 'SingleFlashcardRun { verse: $verse, box: $box }';
  }
}


class MultiFlashcardRun extends FlashcardsState {
  final List<Verse> verses;
  final Box box;
  final int index;

  const MultiFlashcardRun({
    this.verses,
    this.box,
    this.index,
  });

  @override
  List<Object> get props => [verses, box, index];

  @override
  String toString() {
    return 'MultiFlashcardRun { verses: ${verses.length}, box: $box, index: $index }';
  }
}
