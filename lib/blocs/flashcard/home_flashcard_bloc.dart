import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs.dart';

class HomeFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('HomeFlashcardBloc');

  @override
  get defaultHints => di<CurrentAccount>().referenceIncluded
      ? <FlashcardHint>{}
      : {FlashcardHint.subtitle, FlashcardHint.tags};

  late VersesBloc versesBloc;
  late ScoresBloc scoresBloc;
  late EntitiesRepository<VerseEntity> versesRepository;
  late StreamSubscription _launchedSubscription;

  HomeFlashcardBloc() : super(FlashcardLoadInProgress()) {
    versesBloc = di<VersesBloc>();
    scoresBloc = di<ScoresBloc>();
    versesRepository = di<EntitiesRepository<VerseEntity>>();
    _launchedSubscription = nav.appStateStream
        .where((path) => path is HomeFlashcardPath)
        .listen((path) => _launch(path as HomeFlashcardPath));
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    _log.fine(
        '$runtimeType._updateEntitiesFromAction for ${event.runtimeType}');
    _updateEntitiesFromAction(event);
    _log.fine('$runtimeType.nextStateFromAction for ${event.runtimeType}');
    yield* nextStateFromAction(event);
  }

  @override
  Stream<FlashcardState> mapCancelledToState(FlashcardCancelled event) {
    nav.goHome();
    return super.mapCancelledToState(event);
  }

  void _updateEntitiesFromAction(FlashcardAction event) async {
    final run = state as FlashcardRun?;
    final undoBloc = di<UndoBloc>();
    switch (event.action) {
      case VerseAction.COMMITTED:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().committed(run!.verse)],
              wait: false),
        );
        undoBloc.add(UndoAdded([
          Undo(EntityAction.update, <VerseEntity>[run.verse])
        ]));
        break;
      case VerseAction.FORGOTTEN:
        if (!run!.inverse) {
          versesBloc.add(
            EntitiesUpdated<Verse>([VerseService().forgotten(run.verse)],
                wait: false),
          );
          undoBloc.add(UndoAdded([
            Undo(EntityAction.update, <VerseEntity>[run.verse])
          ]));
        }
        break;
      case VerseAction.REMEMBERED:
        if (!run!.inverse) {
          versesBloc.add(
            EntitiesUpdated<Verse>([VerseService().remembered(run.verse)],
                wait: false),
          );
          final score = ScoreEntity(
            vkey: run.verse.id.toString(),
            date: DateService().today,
            change: TextService().countWordsOfText(run.verse.passage),
            accountId: run.verse.accountId!,
          );
          scoresBloc.add(EntitiesAdded<ScoreEntity>([score]));
          undoBloc.add(UndoAdded([
            Undo(EntityAction.update, <VerseEntity>[run.verse]),
            Undo(EntityAction.create, <ScoreEntity>[score]),
          ]));
        }
        break;
      case VerseAction.MOVED_TO_DUE:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().movedToDue(run!.verse)],
              wait: false),
        );
        undoBloc.add(UndoAdded([
          Undo(EntityAction.update, <VerseEntity>[run.verse])
        ]));
        break;
      case VerseAction.MOVED_TO_NEW:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().movedToNew(run!.verse)],
              wait: false),
        );
        undoBloc.add(UndoAdded([
          Undo(EntityAction.update, <VerseEntity>[run.verse])
        ]));
        break;
      default:
        undoBloc.add(UndoCleared());
        break;
    }
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) {
    throw UnimplementedError();
  }

  @override
  Stream<FlashcardState> mapStudiedToState() async* {
    nav.updateHomeFlashcard(activity: HomeActivity.study);
  }

  @override
  void updateNavigation(int verseId) {
    nav.updateHomeFlashcard(id: verseId);
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return path is HomeFlashcardPath;
  }

  Future<void> _launch(HomeFlashcardPath path) async {
    _log.fine('_launch path: $path');
    var (box, verses, isRandom) = await _findBoxOfVerse(path);
    if (box == null) {
      nav.goHome();
      return; // RETURN
    }
    var index = 0;
    if (path.id != null) {
      index = verses.indexWhere((verse) => verse.id == path.id);
      if (index < 0) index = 0;
    }
    if (isRandom || box == VerseBox.KNOWN) {
      final first = verses.removeAt(index);
      if (isRandom) verses.shuffle();
      if (box == VerseBox.KNOWN) {
        final inverseLimit = di<CurrentAccount>().inverseLimit;
        if (inverseLimit > 0 && verses.length > inverseLimit - 1) {
          verses = verses.sublist(index, index + inverseLimit - 1);
        }
      }
      verses = [first, ...verses];
      index = 0;
    }
    add(FlashcardLoaded(
        verses: verses,
        box: box,
        index: index,
        inverse: box == VerseBox.KNOWN));
    nav.updateHomeFlashcard(box: box);
  }

  Future<(VerseBox?, List<Verse>, bool)> _findBoxOfVerse(HomeFlashcardPath path) async {
    VerseBox? box;
    List<Verse> verses = [];
    bool isRandom = false;

    if (di<TabBloc>().state.isBoxed) {
      final verseLists = await Future.wait([
        _orderedVerses(di<OrderedVersesNewBloc>()),
        _orderedVerses(di<OrderedVersesDueBloc>()),
        _orderedVerses(di<OrderedVersesKnownBloc>()),
      ]);
      final i = verseLists
          .indexWhere((it) => it.$1.any((verse) => verse.id == path.id));
      if (i > -1) {
        box = VerseBox.values[i];
        (verses, isRandom) = verseLists[i];
      }
    } else {
      final it = await _orderedVerses(di<OrderedVersesAllBloc>());
      if (it.$1.any((verse) => verse.id == path.id)) {
        box = VerseBox.ALL;
        verses = it.$1;
      }
    }
    return (box, [...verses], isRandom);
  }

  Future<(List<Verse>, bool)> _orderedVerses(OrderedVersesBloc bloc) {
    return bloc.stream
        .startWith(bloc.state)
        .where((orderedState) =>
            [OrderSuccess, OrderFailure].contains(orderedState.runtimeType))
        .map((orderedState) => orderedState is OrderSuccess
            ? (orderedState.verses, orderedState.order == VerseOrder.RANDOM)
            : (<Verse>[], false))
        .first;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
