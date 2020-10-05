import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/score_service.dart';

import 'scores_event.dart';
import 'scores_state.dart';


class ScoresBloc extends Bloc<ScoresEvent, ScoresState> {
  final VersesBloc versesBloc;
  final ScoreService scoreService;
  StreamSubscription versesSubscription;

  ScoresBloc({@required this.versesBloc, @required this.scoreService}) : super(
      versesBloc.state is VersesLoadSuccess ?
      _mapScoresUpdatedToState(ScoresUpdated((versesBloc.state as VersesLoadSuccess).verses), scoreService) :
      ScoresLoadInProgress()
  ) {
    versesSubscription = versesBloc.listen((state) {
      if (state is VersesLoadSuccess) {
        add(ScoresUpdated(state.verses));
      }
    });
  }

  @override
  Stream<ScoresState> mapEventToState(ScoresEvent event) async* {
    if (event is ScoresUpdated) {
      yield _mapScoresUpdatedToState(event, scoreService);
    }
  }

  static ScoresState _mapScoresUpdatedToState(ScoresUpdated event, ScoreService scoreService) {
    return ScoresLoadSuccess(scoreService.numActive(event.verses), scoreService.numDue(event.verses));
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
