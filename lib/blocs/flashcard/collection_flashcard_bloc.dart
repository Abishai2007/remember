import 'package:remem_me/blocs/blocs.dart';

import '../../models/models.dart';
import '../../utils/bloc.dart';

class CollectionFlashcardBloc extends FlashcardBloc {
  final CollectionDetailBloc collectionBloc;

  CollectionFlashcardBloc({required this.collectionBloc})
      : super(FlashcardLoadInProgress());

  @override
  Stream<FlashcardState> mapSingleInitiatedToState(
      SingleFlashcardInitiated event) async* {
    final state =
        await BlocUtil.firstOf<CollectionDetailEvent, CollectionDetailState>(
            collectionBloc,
            [CollectionDetailLoadSuccess, CollectionDetailLoadFailure]);
    if (state is CollectionDetailLoadSuccess) {
      final verse =
          state.collection.verses.firstWhere((verse) => verse.id == event.id);
      add(SingleFlashcardLoaded(verse: verse, box: Box.ALL, inverse: false));
    }
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) {
    throw UnimplementedError();
  }
}
