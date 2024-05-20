import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/models.dart';
import '../../routers/routers.dart';

class CollectionFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('CollectionFlashcardBloc');
  final CollectionDetailBloc collectionBloc;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle};

  late StreamSubscription _launchedSubscription;

  CollectionFlashcardBloc({required this.collectionBloc})
      : super(const FlashcardLoadInProgress()) {
    _launchedSubscription = nav.propagateStream
        .startWith(nav.state)
        .where((path) => path is CollectionsPath && path.verseId != null)
        .listen((path) {
      add(FlashcardInitiated((path as CollectionsPath).verseId!));
    });
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) async* {
    final collectionState = await collectionBloc.stream
        .startWith(collectionBloc.state)
        .firstWhere((state) =>
            state is CollectionDetailLoadSuccess ||
            state is CollectionDetailLoadFailure);
    if (collectionState is CollectionDetailLoadSuccess) {
      final index = collectionState.collection.verses
          .indexWhere((verse) => verse.id == event.id);
      yield* mapLoadedToState(FlashcardLoaded(
          box: null,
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
      di<NavigationCubit>().go(CollectionsPath(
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
    return path is! CollectionsPath || path.id != null && path.verseId != null;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
