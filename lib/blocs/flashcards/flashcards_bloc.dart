import 'dart:async';
import 'package:bloc/bloc.dart';
import '../blocs.dart';

// todo: move business logic to service
class FlashcardsBloc extends Bloc<FlashcardsEvent, FlashcardsState> {
  FlashcardsBloc(FlashcardsState initialState) : super(initialState);

  @override
  Stream<FlashcardsState> mapEventToState(FlashcardsEvent event) async* {
    if (event is SingleFlashcardLoaded) {
      yield* _mapSingleLoadedToState(event);
    } else if (event is MultiFlashcardLoaded) {
      yield* _mapMultiLoadedToState(event);
    }
  }

  Stream<FlashcardsState> _mapSingleLoadedToState(SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(verse: event.verse, box: event.box);
  }


  Stream<FlashcardsState> _mapMultiLoadedToState(MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(verses: event.verses, box: event.box);
  }

}
