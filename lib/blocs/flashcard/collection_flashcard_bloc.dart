import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/models.dart';
import '../../routers/routers.dart';

class CollectionFlashcardBloc extends FlashcardBloc {
  final CollectionDetailBloc collectionBloc;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle};

  CollectionFlashcardBloc({required this.collectionBloc})
      : super(FlashcardLoadInProgress());

  @override
  Stream<FlashcardState> mapInitiatedToState(
      FlashcardInitiated event) async* {
    final collectionState = await collectionBloc.stream
        .startWith(collectionBloc.state)
        .firstWhere((state) =>
            state is CollectionDetailLoadSuccess ||
            state is CollectionDetailLoadFailure);
    if (collectionState is CollectionDetailLoadSuccess) {
      final index = collectionState.collection.verses
          .indexWhere((verse) => verse.id == event.id);
      yield* mapLoadedToState(FlashcardLoaded(
          verses: collectionState.collection.verses,
          index: index,
          inverse: false));
    }
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    yield* nextStateFromAction(event);
  }

  @override
  Stream<FlashcardState> mapStudiedToState() async* {
    var run = state;
    if (run is FlashcardRun) {
      di.get<NavigationCubit>().go(CollectionsPath(
          id: (collectionBloc.state as CollectionDetailLoadSuccess)
              .collection
              .id,
          verseId: run.verse.id,
          activity: CollectionActivity.study));
    }
  }

  @override
  void updateNavigation(int verseId) {
    final path = nav.state;
    if (path is CollectionsPath && path.id != null) {
      nav.go(CollectionsPath(
          id: path.id, activity: path.activity, verseId: verseId));
    }
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return path is CollectionsPath &&
        path.id != null &&
        path.verseId != null;
  }
}
