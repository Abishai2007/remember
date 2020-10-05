import 'dart:async';
import 'package:meta/meta.dart';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final VersesBloc versesBloc;
  StreamSubscription versesSubscription;

  StatsBloc({@required this.versesBloc}) : super(
      versesBloc.state is VersesLoadSuccess ?
      _mapStatsUpdatedToState(StatsUpdated((versesBloc.state as VersesLoadSuccess).verses)) :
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
      yield _mapStatsUpdatedToState(event);
    }
  }

  static StatsState _mapStatsUpdatedToState(StatsUpdated event) {
    int numActive =
        event.verses.where((verse) => !verse.due).toList().length;
    int numDue =
        event.verses.where((verse) => verse.due).toList().length;
    return StatsLoadSuccess(numActive, numDue);
  }

  @override
  Future<void> close() {
    versesSubscription.cancel();
    return super.close();
  }
}
