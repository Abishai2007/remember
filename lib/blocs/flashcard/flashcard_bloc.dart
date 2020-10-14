import 'dart:async';
import 'package:bloc/bloc.dart';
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
    }
  }

  Stream<FlashcardState> _mapSingleLoadedToState(SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(verse: event.verse, box: event.box);
  }


  Stream<FlashcardState> _mapMultiLoadedToState(MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(verses: event.verses, box: event.box);
  }

}
