import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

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

  HomeFlashcardBloc() : super(FlashcardLoadInProgress()) {
    versesBloc = di<VersesBloc>();
    scoresBloc = di<ScoresBloc>();
    versesRepository = di<EntitiesRepository<VerseEntity>>();
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    _log.fine('$runtimeType._updateEntitiesFromAction for ${event.runtimeType}');
    _updateEntitiesFromAction(event);
    _log.fine('$runtimeType.nextStateFromAction for ${event.runtimeType}');
    yield* nextStateFromAction(event);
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
    var run = state;
    if (run is FlashcardRun) {
      di
          .get<NavigationCubit>()
          .go(HomePath(run.box, id: run.verse.id, activity: HomeActivity.study));
    }
  }

  @override
  void updateNavigation(int verseId) {
    var run = state;
    if (run is FlashcardRun) nav.go(HomePath(run.box, id: verseId));
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return path is HomePath && path.id != null;
  }
}
