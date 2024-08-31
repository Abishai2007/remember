import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:time_machine/time_machine.dart';

import '../blocs.dart';

class ScoresBloc extends EntitiesBloc<ScoreEntity, ScoreEntity> {
  static final _log = Logger('ScoresBloc');
  final _goalReachedController = BehaviorSubject<LocalDate>.seeded(
      DateService().today.subtract(const Period(days: 1)));
  late StreamSubscription _goalReachedSubscription;

  ScoresBloc()
      : super(
      repository: di<EntitiesRepository<ScoreEntity>>(),
      initialState: const InitialEntitiesState<ScoreEntity>()) {
    subscribeToAccountSelected();
    _goalReachedSubscription =
        stream.where((s) => s is EntitiesLoadSuccess<ScoreEntity>).listen((
            s) async {
          final today = DateService().today;
          final goalReached = await ScoreService().goalReached(
              (s as EntitiesLoadSuccess<ScoreEntity>).items);
          if (goalReached == today &&
              _goalReachedController.value != goalReached) {
            ScoreService().showGoalReachedMessage();
            _goalReachedController.add(goalReached!);
          } else
          if (goalReached == null && _goalReachedController.value == today) {
            _goalReachedController.add(today.subtract(const Period(days: 1)));
          }
        });
  }

Stream<LocalDate> get goalReachedStream => _goalReachedController.stream;

@override
Future<List<ScoreEntity>> toSorted(Iterable<ScoreEntity> items) async {
  return items.toSet().sortedBy((it) => it.date);
}

@override
Future<List<ScoreEntity>> toModels(Iterable<ScoreEntity> entities) {
  return Future.value(entities.toList());
}

@override
Future<void> close() {
  _goalReachedSubscription.cancel();
  return super.close();
}}
