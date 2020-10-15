import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/models/models.dart';

import '../blocs.dart';

// todo: move business logic to service
class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  FlashcardBloc(FlashcardState initialState) : super(initialState);

  @override
  Stream<FlashcardState> mapEventToState(FlashcardEvent event) async* {
    if (event is SingleFlashcardLoaded) {
      yield* _mapSingleLoadedToState(event);
    } else if (event is MultiFlashcardLoaded) {
      yield* _mapMultiLoadedToState(event);
    } else if (event is FlashcardAction) {
      yield* _mapActionToState(event);
    }
  }

  Stream<FlashcardState> _mapSingleLoadedToState(
      SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(verse: event.verse, box: event.box);
  }

  Stream<FlashcardState> _mapMultiLoadedToState(
      MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(verses: event.verses, box: event.box);
  }

  Stream<FlashcardState> _mapActionToState(FlashcardAction event) async* {
    if (!(state is FlashcardRun)) yield state;
    switch (event.action) {
      case VerseAction.COMMITTED:
        break;
      case VerseAction.FORGOTTEN:
        // TODO: Handle this case.
        break;
      case VerseAction.REMEMBERED:
        // TODO: Handle this case.
        break;
      case VerseAction.TO_DUE:
        // TODO: Handle this case.
        break;
      case VerseAction.TO_NEW:
        // TODO: Handle this case.
        break;
    }
    if (state is MultiFlashcardRun) {
      final run = state as MultiFlashcardRun;
      if (run.index == run.verses.length - 1) {
        yield FlashcardFinished();
      } else {
        yield run.copyWith(index: run.index + 1);
      }
    }
  }

}
