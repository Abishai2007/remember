import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

import '../blocs.dart';

class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  final VersesBloc versesBloc;
  final ScoresBloc scoresBloc;
  final VersesRepository versesRepository;
  final NavigationCubit nav;
  FlashcardState same(FlashcardState result) => result;


  FlashcardBloc(FlashcardState initialState,
      {required this.versesBloc,
      required this.scoresBloc,
      required this.versesRepository,
      required this.nav})
      : super(initialState) {
    registerEvents();
  }


  void registerEvents() {
    on<SingleFlashcardLoaded>((event, emit) =>
        emit.forEach(_mapSingleLoadedToState(event), onData: same));
    on<MultiFlashcardLoaded>((event, emit) =>
        emit.forEach(_mapMultiLoadedToState(event), onData: same));
    on<FlashcardAction>((event, emit) =>
        emit.forEach(_mapActionToState(event), onData: same));
    on<FlipStarted>((event, emit) =>
        emit.forEach(_mapFlipStartedToState(event), onData: same));
    on<FlipEnded>((event, emit) =>
        emit.forEach(_mapFlipEndedToState(event), onData: same));
    on<FlipReset>((event, emit) =>
        emit.forEach(_mapFlipResetToState(event), onData: same));
    on<FlashcardVerseUpdated>((event, emit) =>
        emit.forEach(_mapFlashcardVerseUpdatedToState(event), onData: same));
    on<LineRevealed>((event, emit) =>
        emit.forEach(_mapLineRevealedToState(event), onData: same));
    on<FlashcardHinted>((event, emit) =>
        emit.forEach(_mapHintedToState(), onData: same));
  }

  Stream<FlashcardState> _mapSingleLoadedToState(
      SingleFlashcardLoaded event) async* {
    yield SingleFlashcardRun(
        verse: event.verse,
        box: event.box,
        inverse: event.inverse,
        reverse: [Box.NEW, Box.DUE].contains(event.box) ? true : false);
  }

  Stream<FlashcardState> _mapMultiLoadedToState(
      MultiFlashcardLoaded event) async* {
    yield MultiFlashcardRun(
        verses: [...event.verses],
        box: event.box,
        inverse: event.inverse,
        reverse: false,
        flipping: false);
  }

  Stream<FlashcardState> _mapActionToState(FlashcardAction event) async* {
    if (!(state is FlashcardRun)) yield state;
    _updateEntitiesFromAction(event);
    yield* _nextStateFromAction(event);
  }

  void _updateEntitiesFromAction(FlashcardAction event) {
    final run = state as FlashcardRun?;
    final account = (versesBloc.accountsBloc.state as AccountsLoadSuccess)
        .currentAccount!;
    switch (event.action) {
      case VerseAction.COMMITTED:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().committed(run!.verse)]),
        );
        break;
      case VerseAction.FORGOTTEN:
        if (!run!.inverse) {
          versesBloc.add(
            EntitiesUpdated<Verse>([VerseService().forgotten(run.verse)]),
          );
        }
        break;
      case VerseAction.REMEMBERED:
        if (!run!.inverse) {
          versesBloc.add(
            EntitiesUpdated<Verse>([VerseService().remembered(run.verse)]),
          );
          scoresBloc.add(EntitiesAdded<ScoreEntity>([
            ScoreEntity(
              vkey: run.verse.id.toString(),
              date: LocalDate.today(),
              change: TextService().countWordsOfText(run.verse.passage),
              accountId: run.verse.accountId!,
            )
          ]));
        }
        break;
      case VerseAction.MOVED_TO_DUE:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().movedToDue(run!.verse)]),
        );
        break;
      case VerseAction.MOVED_TO_NEW:
        versesBloc.add(
          EntitiesUpdated<Verse>([VerseService().movedToNew(run!.verse)]),
        );
        break;
      default:
        break;
    }
  }

  Stream<FlashcardState> _nextStateFromAction(FlashcardAction event) async* {
    final run = state;
    if (!(run is MultiFlashcardRun) ||
        event.action == VerseAction.REMEMBERED && run.verses.length == 1 ||
        event.action == VerseAction.FORGOTTEN &&
            run.verses.length == 1 &&
            !run.inverse) {
      yield FlashcardEnd();
    } else {
      yield _nextMultiFlashcardRun(run, event);
    }
  }

  MultiFlashcardRun _nextMultiFlashcardRun(
      MultiFlashcardRun run, FlashcardAction event) {
    final countRemembered = event.action == VerseAction.REMEMBERED
        ? run.countRemembered + 1
        : run.countRemembered;
    final countForgotten = event.action == VerseAction.FORGOTTEN
        ? run.countForgotten + 1
        : run.countForgotten;
    late MultiFlashcardRun nextState;
    if (event.action == VerseAction.REMEMBERED ||
        event.action == VerseAction.FORGOTTEN && !run.inverse) {
      nextState = run.copyWith(
          index: run.index % (run.verses.length - 1),
          verses: [
            ...run.verses.sublist(0, run.index),
            ...run.verses.sublist(run.index + 1)
          ],
          countRemembered: countRemembered,
          countForgotten: countForgotten,
          reverse: false,
          visible: false,
          revealLines: 0);
    } else {
      nextState = run.copyWith(
          index: (run.index + 1) % run.verses.length,
          verses: [...run.verses],
          countForgotten: countForgotten,
          reverse: false,
          visible: false,
          revealLines: 0);
    }
    nav.go(HomePath(id: nextState.verse.id));
    return nextState;
  }

  Stream<FlashcardState> _mapFlipStartedToState(FlipStarted event) async* {
    if (state is FlashcardRun)
      yield (state as FlashcardRun).copyWith(flipping: true);
  }

  Stream<FlashcardState> _mapFlipEndedToState(FlipEnded event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(
          reverse: !run.reverse, flipping: false, hinting: false);
    }
  }

  Stream<FlashcardState> _mapFlipResetToState(FlipReset event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(reverse: false, visible: true);
    }
  }

  Stream<FlashcardState> _mapFlashcardVerseUpdatedToState(
      FlashcardVerseUpdated event) async* {
    if (state is SingleFlashcardRun) {
      final run = state as SingleFlashcardRun;
      yield run.copyWith(verse: event.verse);
    } else if (state is MultiFlashcardRun) {
      final run = state as MultiFlashcardRun;
      yield run.copyWith(
          verses: run.verses
              .map((verse) => verse.id == event.verse.id ? event.verse : verse)
              .toList());
    }
  }

  Stream<FlashcardState> _mapHintedToState() async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(hinting: true);
    }
  }

  Stream<FlashcardState> _mapLineRevealedToState(LineRevealed event) async* {
    if (state is FlashcardRun) {
      final run = state as FlashcardRun;
      yield run.copyWith(revealLines: event.lines ?? (run.revealLines + 1));
    }
  }
}
