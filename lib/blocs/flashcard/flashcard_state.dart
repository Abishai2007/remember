import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
  final Box box;
  final bool flipping;
  final bool reverse;
  final bool visible;
  Verse get verse;

  const FlashcardRun(
      {@required this.box,
      @required this.reverse,
      @required this.flipping,
      @required this.visible,
      });

  FlashcardRun copyWith({
    bool reverse,
    bool flipping,
    bool visible,
  });
}

class SingleFlashcardRun extends FlashcardRun {
  final Verse verse;

  const SingleFlashcardRun({
    @required this.verse,
    @required box,
    reverse = false,
    flipping = false,
    visible = true,
  }) : super(
            box: box,
            reverse: reverse,
            flipping: flipping,
            visible: visible);

  @override
  List<Object> get props => [verse, box, reverse, flipping, visible];

  @override
  SingleFlashcardRun copyWith({
    bool reverse,
    bool flipping,
    bool visible,
    bool last,
  }) {
    return SingleFlashcardRun(
      verse: this.verse,
      box: this.box,
      reverse: reverse ?? this.reverse,
      flipping: flipping ?? this.flipping,
      visible: visible ?? this.visible,
    );
  }

  @override
  String toString() {
    return 'SingleFlashcardRun { verse: $verse, box: $box, reverse: $reverse, flipping: $flipping, visible: $visible }';
  }
}

class MultiFlashcardRun extends FlashcardRun {
  final List<Verse> verses;
  final int index;

  const MultiFlashcardRun({
    @required this.verses,
    @required box,
    reverse = false,
    flipping = false,
    visible = true,
    this.index = 0,
  }) : super(
            box: box,
            reverse: reverse,
            flipping: flipping,
            visible: visible);

  @override
  Verse get verse => verses[index];

  @override
  List<Object> get props => [verses, box, index, reverse, flipping, visible];

  @override
  MultiFlashcardRun copyWith({
    bool reverse,
    bool flipping,
    bool visible,
    int index,
  }) {
    return MultiFlashcardRun(
      verses: this.verses,
      box: this.box,
      reverse: reverse ?? this.reverse,
      flipping: flipping ?? this.flipping,
      visible: visible ?? this.visible,
      index: index ?? this.index,
    );
  }

  @override
  String toString() {
    return 'MultiFlashcardRun { verses: ${verses.length}, box: $box, '
        'reverse: $reverse, flipping: $flipping, visible: $visible, '
        'index: $index }';
  }
}
