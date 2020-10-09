import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';

import '../../models/box_tab.dart';
class TabBloc extends Bloc<TabEvent, BoxTab> {
  TabBloc() : super(BoxTab.NEW);

  @override
  Stream<BoxTab> mapEventToState(TabEvent event) async* {
    if (event is TabUpdated) {
      yield event.tab;
    }
  }
}
