import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';

import 'tab_state.dart';
class TabBloc extends Bloc<TabEvent, TabState> {
  TabBloc() : super(TabState.NEW);

  @override
  Stream<TabState> mapEventToState(TabEvent event) async* {
    if (event is TabUpdated) {
      yield event.tab;
    }
  }
}
