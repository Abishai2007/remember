import 'package:remem_me/blocs/blocs.dart';

import '../../models/models.dart';
import '../../utils/bloc.dart';

class CollectionFlashcardBloc extends FlashcardBloc {
  final CollectionDetailBloc collectionBloc;

  CollectionFlashcardBloc({int? verseId, required this.collectionBloc})
      : super(FlashcardLoadInProgress()) {
    if (verseId != null) {
      BlocUtil.first<CollectionDetailLoadSuccess>(collectionBloc).then((state) {
        final verse =
            state.collection.verses.firstWhere((verse) => verse.id == verseId);
        add(SingleFlashcardLoaded(verse: verse, box: Box.KNOWN, inverse: true));
      });
    }
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) {
    // TODO: implement mapActionToState
    throw UnimplementedError();
  }
}
