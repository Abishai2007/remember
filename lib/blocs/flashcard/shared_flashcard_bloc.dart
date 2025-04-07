import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/collection_paths.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/models.dart';
import '../../routers/routers.dart';

class SharedFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('SharedFlashcardBloc');
  final VersesRepository repository;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle};

  late StreamSubscription _launchedSubscription;

  SharedFlashcardBloc({required this.repository})
      : super(const FlashcardLoadInProgress()) {
    _launchedSubscription = nav.propagateStream
        .startWith(nav.state)
        .where((path) => path is SharedPath)
        .listen((path) {
      add(FlashcardInitiated((path as SharedPath).verseId));
    });
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) async* {
    yield FlashcardLoadInProgress();
    final verse = await repository.read(event.id);
    if (verse != null) {
      yield* mapLoadedToState(FlashcardLoaded(
          box: null,
          verses: [verse],
          index: index,
          inverse: false,
          discrete: true));
    }
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    yield* nextStateFromAction(event);
  }

  @override
  Stream<FlashcardState> mapStudiedToState() async* {
    final path = nav.state;
    if (path is SharedFlashcardPath) {
      nav.go(path.study);
    }
  }

  @override
  void updateNavigation(int verseId) {
    final path = nav.state;
    if (path is SharedFlashcardPath) {
      nav.go(path.copyWith(verseId: verseId));
    }
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return path is! SharedsPath || path is SharedFlashcardPath;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
