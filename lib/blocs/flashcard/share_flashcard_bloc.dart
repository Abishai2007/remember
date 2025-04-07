import 'dart:async';

import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/collection_paths.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/models.dart';
import '../../routers/routers.dart';

class ShareFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('ShareFlashcardBloc');
  final EntitiesRepositoryHttp<VerseEntity> repository;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle};

  late StreamSubscription _launchedSubscription;

  ShareFlashcardBloc({required this.repository})
      : super(const FlashcardLoadInProgress()) {
    _launchedSubscription = nav.propagateStream
        .startWith(nav.state)
        .where((path) => path is SharePath)
        .listen((path) {
      add(FlashcardInitiated((path as SharePath).verseId));
    });
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) async* {
    yield FlashcardLoadInProgress();
    final verse = await repository.read(event.id);
    yield* mapLoadedToState(FlashcardLoaded(
        box: null,
        verses: [Verse.fromEntity(verse)],
        index: 0,
        inverse: false,
        discrete: true));
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    yield* nextStateFromAction(event);
  }

  @override
  Stream<FlashcardState> mapStudiedToState() async* {
    final path = nav.state;
    if (path is SharePath) {
      nav.go(path.study);
    }
  }

  @override
  void updateNavigation(int verseId) {
    final path = nav.state;
    if (path is SharePath) {
      nav.go(path.copyWith(verseId: verseId));
    }
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return true;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
