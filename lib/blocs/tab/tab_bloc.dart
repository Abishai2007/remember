import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';

import '../../models/box.dart';

class TabBloc extends Bloc<TabEvent, TabState> {
  TabBloc() : super(const TabState(true, VerseBox.NEW)) {
    on<TabUpdated>((event, emit) => emit(state.copyWith(
        box: event.box,
        launches:
            event.isLaunched ? state.launches + 1 : state.launches)));
    on<BoxedToggled>(
        (event, emit) => emit(state.copyWith(isBoxed: !state.isBoxed)));
  }
}
