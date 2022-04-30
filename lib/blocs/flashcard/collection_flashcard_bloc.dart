import 'package:remem_me/blocs/blocs.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/models.dart';

class CollectionFlashcardBloc extends FlashcardBloc {
  final CollectionDetailBloc collectionBloc;

  CollectionFlashcardBloc({required this.collectionBloc})
      : super(FlashcardLoadInProgress());

  @override
  Stream<FlashcardState> mapSingleInitiatedToState(
      SingleFlashcardInitiated event) async* {
    final collectionState = await collectionBloc.stream.startWith(
        collectionBloc.state).firstWhere((state) =>
    state is CollectionDetailLoadSuccess ||
        state is CollectionDetailLoadFailure);
    if (collectionState is CollectionDetailLoadSuccess) {
      final verse =
      collectionState.collection.verses.firstWhere((verse) =>
      verse.id == event.id);
      yield* mapSingleLoadedToState(
          SingleFlashcardLoaded(verse: verse, box: Box.ALL, inverse: false));
    }
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) {
    throw UnimplementedError();
  }
}
