import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionEvent, List<int>> {
  final TabBloc tabBloc;
  StreamSubscription tabSubscription;


  SelectionBloc({@required this.tabBloc}) : super([]) {
    tabSubscription = tabBloc.listen((state) {
        add(BoxUpdated(state));
    });
  }


  @override
  Stream<List<int>> mapEventToState(SelectionEvent event) async* {
    if(event is SelectionUpdated) {
      yield event.ids;
    } else if(event is BoxUpdated) {
      yield [];
    }
  }


  @override
  Future<void> close() {
    tabSubscription.cancel();
    return super.close();
  }

}
