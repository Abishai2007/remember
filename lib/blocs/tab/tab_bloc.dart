import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';
import 'package:remem_me/models/models.dart';

class TabBloc extends Bloc<TabEvent, AppTab> {
  TabBloc() : super(AppTab.verses);

  @override
  Stream<AppTab> mapEventToState(TabEvent event) async* {
    if (event is TabUpdated) {
      yield event.tab;
    }
  }
}
