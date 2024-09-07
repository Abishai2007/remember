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
  static final LocalDate _initialDate = LocalDate(2010, 3, 24);
  static final _log = Logger('ScoresBloc');
  final _goalReachedController =
      BehaviorSubject<LocalDate>.seeded(_initialDate);
  late StreamSubscription _selfSubscription;
  late StreamSubscription _todaySubscription;

  ScoresBloc()
      : super(
            repository: di<EntitiesRepository<ScoreEntity>>(),
            initialState: const InitialEntitiesState<ScoreEntity>()) {
    subscribeToAccountSelected();
    _selfSubscription = stream
        .where((state) => state is EntitiesLoadSuccess<ScoreEntity>)
        .listen((state) async {
      final today = DateService().today;
      _updateGoalReached(today);
    });
    _todaySubscription = DateService().todayStream.listen((today) async {
      _updateGoalReached(today);
    });
  }

  Future<void> _updateGoalReached(LocalDate today) async {
    final scores = (state as EntitiesLoadSuccess<ScoreEntity>).items;
    final hasGoalReached = await ScoreService().goalReached(scores, today);
    if (hasGoalReached && _goalReachedController.value != today) {
      ScoreService().showGoalReachedMessage();
      _goalReachedController.add(today);
    } else if (!hasGoalReached && _goalReachedController.value == today) {
      _goalReachedController.add(_initialDate);
    }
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
    _selfSubscription.cancel();
    _todaySubscription.cancel();
    return super.close();
  }
}
