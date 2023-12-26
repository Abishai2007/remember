import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/tab/tab.dart';

import '../../models/box.dart';
import '../../routers/routers.dart';

class TabBloc extends Bloc<TabEvent, TabState> {
  StreamSubscription? navSubscription;

  TabBloc() : super(const TabState(true, VerseBox.NEW)) {
    navSubscription = di<NavigationCubit>()
        .stream
        .where((path) => path is HomePath)
        .distinct((prev, next) => prev is! HomePath || next is HomePath && prev.box == next.box)
        .listen((path) {
      if (path is HomePath) {
        var next = state.copyWith(
            isBoxed: path.box != VerseBox.ALL,
            box: path.box == VerseBox.ALL ? state.box : path.box);
        emit(next);
      }
    });

    on<TabUpdated>((event, emit) => emit(state.copyWith(
        box: event.box,
        isBoxed: event.isBoxed ?? state.isBoxed,
        launches: event.isLaunched ? state.launches + 1 : state.launches)));
    on<BoxedToggled>(
        (event, emit) => emit(state.copyWith(isBoxed: !state.isBoxed)));
  }
}
