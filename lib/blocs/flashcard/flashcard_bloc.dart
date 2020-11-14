import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../blocs.dart';

// todo: move business logic to service
class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  final VersesBloc versesBloc;

  FlashcardBloc(FlashcardState initialState, {@required this.versesBloc}) : super(initialState);

  @override
  Stream<FlashcardState> mapEventToState(FlashcardEvent event) async* {
    if (event is SingleFlashcardLoaded) {
      yield* _mapSingleLoadedToState(event);
    } else if (event is MultiFlashcardLoaded) {
      yield* _mapMultiLoadedToState(event);
    } else if (event is FlashcardAction) {
      yield* _mapActionToState(event);
    } else if (event is FlashcardFlippedInProgress) {
      yield* _mapFlippedInProgressToState(event);
    } else if (event is FlashcardFlippedSuccess) {
      yield* _mapFlippedSuccessToState(event);
    } else if (event is FlashcardResetSuccess) {
      yield* _mapResetSuccessToState(event);
    }
  }

  Stream<FlashcardState> _mapSingleLoadedToState(
      SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(
        verse: event.verse,
        box: event.box,
        reverse: [Box.NEW, Box.DUE].contains(event.box) ? true : false);
  }

  Stream<FlashcardState> _mapMultiLoadedToState(
      MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(
        verses: event.verses, box: event.box, reverse: false, flipping: false);
  }

  Stream<FlashcardState> _mapActionToState(FlashcardAction event) async* {
    if (!(state is FlashcardRun)) yield state;
    final run = state as FlashcardRun;
    switch (event.action) {
      case VerseAction.COMMITTED:
        versesBloc.add(
          EntityUpdated(
            VerseService().committed(run.verse),
          ),
        );
        break;
      case VerseAction.FORGOTTEN:
        versesBloc.add(
          EntityUpdated(
            VerseService().forgotten(run.verse),
          ),
        );        break;
      case VerseAction.REMEMBERED:
        versesBloc.add(
          EntityUpdated(
            VerseService().remembered(run.verse),
          ),
        );        break;
      case VerseAction.MOVED_TO_DUE:
        versesBloc.add(
          EntityUpdated(
            VerseService().movedToDue(run.verse),
          ),
        );        break;
      case VerseAction.MOVED_TO_NEW:
        versesBloc.add(
          EntityUpdated(
            VerseService().movedToNew(run.verse),
          ),
        );        break;
    }
    if (state is SingleFlashcardRun) {
      yield FlashcardFinished();
    } else if (state is MultiFlashcardRun) {
      final run = state as MultiFlashcardRun;
      if(run.index == run.verses.length - 1) {
        yield FlashcardFinished();
      } else {
        yield run.copyWith(
            index: run.index + 1, reverse: false, visible: false);
      }
    }
  }

  Stream<FlashcardState> _mapFlippedInProgressToState(
      FlashcardFlippedInProgress event) async* {
    if (state is FlashcardRun)
      yield (state as FlashcardRun).copyWith(flipping: true);
  }

  Stream<FlashcardState> _mapFlippedSuccessToState(
      FlashcardFlippedSuccess event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(reverse: !run.reverse, flipping: false);
    }
  }

  Stream<FlashcardState> _mapResetSuccessToState(
      FlashcardResetSuccess event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(reverse: false, visible: true);
    }
  }
}
