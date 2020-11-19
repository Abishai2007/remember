import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/selection/selection.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionUpdated, List<int>> {
  final TabBloc tabBloc;
  // todo: reset selection on TabUpdated

  SelectionBloc({@required this.tabBloc}) : super([]);

  @override
  Stream<List<int>> mapEventToState(SelectionUpdated event) async* {
      yield event.ids;
  }

}
