import 'package:flutter_bloc/flutter_bloc.dart';

import 'tab_state.dart';
import 'tab_event.dart';

class TabBloc extends Bloc<TabEvent, TabState> {
  TabBloc() : super(TabState.NEW);

  @override
  Stream<TabState> mapEventToState(TabEvent event) async* {
    if (event is TabUpdated) {
      yield event.tab;
    }
  }
}