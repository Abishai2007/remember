import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/score_service.dart';


class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final VersesBloc versesBloc;
  final ScoreService scoreService;
  StreamSubscription versesSubscription;

  StatsBloc({@required this.versesBloc, @required this.scoreService}) : super(
      versesBloc.state is VersesLoadSuccess ?
      _mapStatsUpdatedToState(StatsUpdated((versesBloc.state as VersesLoadSuccess).verses), scoreService) :
      StatsLoadInProgress()
  ) {
    versesSubscription = versesBloc.listen((state) {
      if (state is VersesLoadSuccess) {
        add(StatsUpdated(state.verses));
      }
    });
  }

  @override
  Stream<StatsState> mapEventToState(StatsEvent event) async* {
    if (event is StatsUpdated) {
      yield _mapStatsUpdatedToState(event, scoreService);
    }
  }

  static StatsState _mapStatsUpdatedToState(StatsUpdated event, ScoreService scoreService) {
    return StatsLoadSuccess(scoreService.numActive(event.verses), scoreService.numDue(event.verses));
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
