import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/undo.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoreEntity> {
  static final LocalDate _initialDate = LocalDate(2010, 3, 24);
  static final _log = Logger('ScoresBloc');
  final _goalReachedController =
      BehaviorSubject<LocalDate>.seeded(_initialDate);
  late StreamSubscription _todaySubscription;
  late StreamSubscription _scoresSubscription;
  // Store last processed date to avoid duplicate processing
  LocalDate? _lastProcessedDate;

  ScoresBloc()
      : super(initialState: const InitialEntitiesState<ScoreEntity>()) {
    subscribeToAccountSelected();

    // Listen to date changes for goal tracking
    _todaySubscription =
        I<DateService>().todayStream.skip(1).listen((today) async {
      final state = this.state;
      if (state is EntitiesLoadSuccess<ScoreEntity>) {
        _updateGoalReached(scores: state.items, date: today);

        // If the date has changed, check if we need to merge scores
        if (_lastProcessedDate == null || today > _lastProcessedDate!) {
          _processMergeScores(state);
        }
      }
    });

    // Listen to state changes to handle initial loading and account changes
    _scoresSubscription = stream
        .where((state) => state is EntitiesLoadSuccess<ScoreEntity>)
        .cast<EntitiesLoadSuccess<ScoreEntity>>()
        .listen((state) async {
      await _processMergeScores(state);
    });
  }

  // Extract the merging logic to a separate method to avoid duplication
  Future<void> _processMergeScores(EntitiesLoadSuccess<ScoreEntity> state) async {
    final today = I<DateService>().today;
    // Store the current date to avoid processing multiple times on the same day
    _lastProcessedDate = today;

    final lastScoreDate = I<Settings>().getDate(Settings.SCORE_DATE);
    if (state.items.isNotEmpty &&
        (lastScoreDate == null || lastScoreDate < state.items[0].date)) {
      final updatedScores =
          await I<ScoreService>().mergeScores(scores: state.items);
      if (updatedScores.isNotEmpty) {
        add(EntitiesUpdated<ScoreEntity>(updatedScores));
        I<Settings>().putDate(Settings.SCORE_DATE, today);
      }
    }
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEventToState(EntitiesEvent<ScoreEntity> event) async* {
    if (event is OldScoresDeleted) {
      yield* mapOldScoresDeletedToState(event);
    } else {
      yield* super.mapEventToState(event);
    }
  }

  Stream<EntitiesState<ScoreEntity>> mapOldScoresDeletedToState(OldScoresDeleted event) async* {
    final currentState = state;
    if (currentState is EntitiesLoadSuccess<ScoreEntity>) {
      try {
        // Use ScoreService to mark old scores as deleted
        final deletedScores = await I<ScoreService>().markOldScoresAsDeleted(
          currentState.items,
          event.cutoffDate,
        );
        
        if (deletedScores.isNotEmpty) {
          // Create undo items
          I<UndoBloc>().add(UndoAdded([
            Undo(EntityAction.delete, deletedScores.map((s) => s.copyWith(deleted: false)).toList())
          ]));
          
          // Update the scores
          add(EntitiesUpdated<ScoreEntity>(deletedScores));
        }
      } catch (e) {
        _log.severe('Failed to delete old scores: $e');
        yield EntitiesLoadFailure<ScoreEntity>('Failed to delete old scores');
      }
    }
  }

  @override
  EntitiesRepository<ScoreEntity> get repository =>
      I<EntitiesRepository<ScoreEntity>>();

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<ScoreEntity> event) {
    return super.mapEntitiesLoadedToState(event).doOnData(_doOnData());
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesAddedToState(
      EntitiesAdded<ScoreEntity> event) {
    _log.fine('$runtimeType.mapEntitiesAddedToState for ${event.runtimeType}');
    final success = state as EntitiesLoadSuccess<ScoreEntity>;
    /* prevent multiple scoring for the same verse */
    final newScores = event.entities
        .where((newScore) => !success.items.any((score) =>
            score.date == newScore.date && score.vkey == newScore.vkey))
        .toList();
    event = EntitiesAdded<ScoreEntity>(newScores, persist: event.persist);
    return super
        .mapEntitiesAddedToState(event)
        .where((state) =>
            state is! EntitiesLoadSuccess<ScoreEntity> || !state.isUpdating)
        .doOnData(_doOnData(hasScored: true));
  }

  @override
  Stream<EntitiesState<ScoreEntity>> mapEntitiesUpdatedToState(
      EntitiesUpdated<ScoreEntity> event) {
    return super
        .mapEntitiesUpdatedToState(event)
        .where((state) =>
            state is! EntitiesLoadSuccess<ScoreEntity> || !state.isUpdating)
        .doOnData(_doOnData());
  }

  void Function(EntitiesState<ScoreEntity>) _doOnData(
          {bool hasScored = false}) =>
      (state) {
        if (state is EntitiesLoadSuccess<ScoreEntity>) {
          _updateGoalReached(
            scores: state.items,
            date: I<DateService>().today,
            hasScored: hasScored,
          );
        }
      };

  Future<void> _updateGoalReached({
    required List<ScoreEntity> scores,
    required LocalDate date,
    bool hasScored = false,
  }) async {
    final hasGoalReached = await ScoreService().goalReached(scores, date);
    if (hasGoalReached && _goalReachedController.value != date) {
      if (hasScored) ScoreService().showGoalReachedMessage();
      _goalReachedController.add(date);
    } else if (!hasGoalReached && _goalReachedController.value == date) {
      _goalReachedController.add(_initialDate);
    }
  }

  Stream<LocalDate> get goalReachedStream => _goalReachedController.stream;

  @override
  Future<List<ScoreEntity>> toSorted(Iterable<ScoreEntity> items) async {
    LocalDate sortedBy(ScoreEntity it) => it.date;
    return compute(ListUtil.toSorted<ScoreEntity, LocalDate>,
        (items: items, sortedBy: sortedBy));
  }

  @override
  Future<List<ScoreEntity>> toModels(Iterable<ScoreEntity> entities) {
    return Future.value(entities.toList());
  }

  @override
  Future<void> close() {
    _todaySubscription.cancel();
    _scoresSubscription.cancel();
    return super.close();
  }
}
