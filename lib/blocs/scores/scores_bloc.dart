import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository_core/repository_core.dart';


import 'scores_event.dart';
import 'scores_state.dart';


class ScoresBloc extends Bloc<ScoresEvent, ScoresState> {
  final VersesBloc versesBloc;
  final ScoreService scoreService;
  StreamSubscription versesSubscription;

  ScoresBloc({@required this.versesBloc, @required this.scoreService}) : super(
      versesBloc.state is EntitiesLoadSuccess<Verse> ?
      _mapScoresUpdatedToState(ScoresUpdated((versesBloc.state as EntitiesLoadSuccess<Verse>).entities), scoreService) :
      ScoresLoadInProgress()
  ) {
    versesSubscription = versesBloc.listen((state) {
      if (state is EntitiesLoadSuccess<Verse>) {
        add(ScoresUpdated(state.entities));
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
