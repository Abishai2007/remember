import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../../paths/paths.dart';
import '../blocs.dart';

class HomeFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('HomeFlashcardBloc');

  @override
  get defaultHints => I<CurrentAccount>().referenceIncluded
      ? <FlashcardHint>{}
      : {FlashcardHint.subtitle, FlashcardHint.tags};

  late VersesBloc versesBloc;
  late ScoresBloc scoresBloc;
  late EntitiesRepository<VerseEntity> versesRepository;
  late StreamSubscription _launchedSubscription;

  HomeFlashcardBloc([super.initialState = const FlashcardLoadInProgress()]) {
    versesBloc = I<VersesBloc>();
    scoresBloc = I<ScoresBloc>();
    versesRepository = I<EntitiesRepository<VerseEntity>>();
    _launchedSubscription = nav.stream
        .distinct() // Ensure we only react to actual changes
        .pairwise() // Emit pairs of consecutive events
        .where((pair) =>
            pair.first is! HomeFlashcardPath && pair.last is HomeFlashcardPath)
        .map((pair) => pair.last as HomeFlashcardPath)
        .listen(_launch);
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
    final undoBloc = I<UndoBloc>();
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
          scoresBloc.add(EntitiesAdded([score]));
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
    final path = nav.state;
    if (path is HomeFlashcardPath) {
      nav.go(path.study);
    }
  }

  @override
  void updateNavigation(int verseId) {
    final path = nav.state;
    if (path is HomeFlashcardPath) {
      nav.go(path.copyWith(id: verseId));
    }
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return path is! HomePath || path is HomeFlashcardPath;
  }

  Future<void> _launch(HomeFlashcardPath path) async {
    _log.fine('_launch path: $path');
    var (box, verses) = await _findBoxOfVerse(path);
    if (box == null) {
      nav.goHome();
      return; // RETURN
    }
    var index = verses.indexWhere((verse) => verse.id == path.id);
    if (box == VerseBox.KNOWN) {
      final inverseLimit = I<CurrentAccount>().inverseLimit;
      if (inverseLimit > 0 && verses.length > inverseLimit) {
        if (index + inverseLimit > verses.length) {
          index = index + inverseLimit - verses.length;
          verses = verses.sublist(verses.length - inverseLimit, verses.length);
        } else {
          verses = verses.sublist(index, index + inverseLimit);
          index = 0;
        }
      }
    }
    add(FlashcardLoaded(
        verses: verses,
        box: box,
        index: index,
        reverse: false,
        inverse: box == VerseBox.KNOWN));
    //nav.updateHomeFlashcard(box: box);
    I<TabBloc>().add(TabUpdated(box, propagates: true));
  }

  Future<(VerseBox?, List<Verse>)> _findBoxOfVerse(
      HomeFlashcardPath path) async {
    VerseBox? box;
    List<Verse> verses = [];
    if (I<TabBloc>().state.isBoxed) {
      final verseLists = await Future.wait([
        _orderedVerses(I<OrderedVersesNewBloc>()),
        _orderedVerses(I<OrderedVersesDueBloc>()),
        _orderedVerses(I<OrderedVersesKnownBloc>()),
      ]);
      final i =
          verseLists.indexWhere((it) => it.any((verse) => verse.id == path.id));
      if (i > -1) {
        box = VerseBox.values[i];
        verses = verseLists[i];
      }
    } else {
      final it = await _orderedVerses(I<OrderedVersesAllBloc>());
      if (it.any((verse) => verse.id == path.id)) {
        box = VerseBox.ALL;
        verses = it;
      }
    }
    return (box, [...verses]);
  }

  Future<List<Verse>> _orderedVerses(OrderedVersesBloc bloc) {
    return bloc.stream
        .startWith(bloc.state)
        .where((orderedState) =>
            [OrderSuccess, OrderFailure].contains(orderedState.runtimeType))
        .map((orderedState) =>
            orderedState is OrderSuccess ? orderedState.verses : <Verse>[])
        .first;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
