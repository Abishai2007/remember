import 'dart:async';
import 'package:meta/meta.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_verses/blocs/blocs.dart';

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final VersesBloc versesBloc;
  StreamSubscription versesSubscription;

  StatsBloc({@required this.versesBloc}) : super(StatsLoadInProgress()) {
    versesSubscription = versesBloc.listen((state) {
      if (state is VersesLoadSuccess) {
        add(StatsUpdated(state.verses));
      }
    });
  }

  @override
  Stream<StatsState> mapEventToState(StatsEvent event) async* {
    if (event is StatsUpdated) {
      int numActive =
          event.verses.where((verse) => !verse.complete).toList().length;
      int numCompleted =
          event.verses.where((verse) => verse.complete).toList().length;
      yield StatsLoadSuccess(numActive, numCompleted);
    }
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
