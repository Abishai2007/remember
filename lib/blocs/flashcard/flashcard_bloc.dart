import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

import '../blocs.dart';

// todo: make abstract, implementation for home + implementation for collections

abstract class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  FlashcardBloc(FlashcardState initialState) : super(initialState) {
    on<FlashcardEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (FlashcardState result) => result),
        transformer: sequential()); // process events sequentially
  }

  Stream<FlashcardState> mapEventToState(FlashcardEvent event) async* {
    if (event is SingleFlashcardInitiated) {
      yield* mapSingleInitiatedToState(event);
    } else if (event is SingleFlashcardLoaded) {
      yield* mapSingleLoadedToState(event);
    } else if (event is MultiFlashcardLoaded) {
      yield* mapMultiLoadedToState(event);
    } else if (event is FlashcardAction) {
      yield* mapActionToState(event);
    } else if (event is FlipStarted) {
      yield* mapFlipStartedToState(event);
    } else if (event is FlipEnded) {
      yield* mapFlipEndedToState(event);
    } else if (event is FlipReset) {
      yield* mapFlipResetToState(event);
    } else if (event is FlashcardVerseUpdated) {
      yield* mapFlashcardVerseUpdatedToState(event);
    } else if (event is LineRevealed) {
      yield* mapLineRevealedToState(event);
    } else if (event is FlashcardHinted) {
      yield* mapHintedToState();
    }
  }

  Stream<FlashcardState> mapSingleInitiatedToState(
      SingleFlashcardInitiated event);

  Stream<FlashcardState> mapSingleLoadedToState(
      SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(
        verse: event.verse,
        box: event.box,
        inverse: event.inverse,
        reverse: [Box.NEW, Box.DUE].contains(event.box) ? true : false);
  }

  Stream<FlashcardState> mapMultiLoadedToState(
      MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(
        verses: [...event.verses],
        box: event.box,
        inverse: event.inverse,
        reverse: false,
        flipping: false);
  }

  Stream<FlashcardState> mapActionToState(FlashcardAction event);

  Stream<FlashcardState> mapFlipStartedToState(FlipStarted event) async* {
    if (state is FlashcardRun)
      yield (state as FlashcardRun).copyWith(flipping: true);
  }

  Stream<FlashcardState> mapFlipEndedToState(FlipEnded event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(
          reverse: !run.reverse, flipping: false, hinting: false);
    }
  }

  Stream<FlashcardState> mapFlipResetToState(FlipReset event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(reverse: false, visible: true);
    }
  }

  Stream<FlashcardState> mapFlashcardVerseUpdatedToState(
      FlashcardVerseUpdated event) async* {
    if (state is SingleFlashcardRun) {
      final run = state as SingleFlashcardRun;
      yield run.copyWith(verse: event.verse);
    } else if (state is MultiFlashcardRun) {
      final run = state as MultiFlashcardRun;
      yield run.copyWith(
          verses: run.verses
              .map((verse) => verse.id == event.verse.id ? event.verse : verse)
              .toList());
    }
  }

  Stream<FlashcardState> mapHintedToState() async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(hinting: true);
    }
  }

  Stream<FlashcardState> mapLineRevealedToState(LineRevealed event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(revealLines: event.lines ?? (run.revealLines + 1));
    }
  }
}
