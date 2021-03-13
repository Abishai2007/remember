import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionEvent, SelectionState> {
  final TabBloc tabBloc;
  final VersesBloc versesBloc;
  StreamSubscription tabSubscription;
  StreamSubscription versesSubscription;

  SelectionBloc({
    @required this.tabBloc,
    @required this.versesBloc,
  }) : super(SelectionState({})) {
    tabSubscription = tabBloc.listen((state) {
      add(SelectionCleared());
    });
    versesSubscription = versesBloc.listen((state) {
      add(SelectionCleared());
    });

  }

  @override
  Stream<SelectionState> mapEventToState(SelectionEvent event) async* {
    if (event is SelectionUpdated) {
      yield SelectionState(event.selection);
    } else if (event is SelectionCleared) {
      yield SelectionState({});
    } else if (event is SearchActivated) {
      yield state.copyWith(isSearchActive: true);
    } else if (event is SearchDeactivated) {
      yield state.copyWith(isSearchActive: false);
    }
  }

  @override
  Future<void> close() {
    tabSubscription.cancel();
    versesSubscription.cancel();
    return super.close();
  }
}
