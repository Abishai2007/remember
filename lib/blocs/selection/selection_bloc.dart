import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/models/models.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionEvent, Map<int, Verse>> {
  final TabBloc tabBloc;
  StreamSubscription tabSubscription;


  SelectionBloc({@required this.tabBloc}) : super({}) {
    tabSubscription = tabBloc.listen((state) {
        add(BoxUpdated(state));
    });
  }


  @override
  Stream<Map<int, Verse>> mapEventToState(SelectionEvent event) async* {
    if(event is SelectionUpdated) {
      yield event.verses;
    } else if(event is BoxUpdated) {
      yield {};
    } else if(event is SelectionEntryUpdated) {
      final updatedSelection = Map<int, Verse>.of(state);
      updatedSelection[event.verse.id] = event.verse;
      yield updatedSelection;
    }
  }


  @override
  Future<void> close() {
    tabSubscription.cancel();
    return super.close();
  }

}
