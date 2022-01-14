import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/tab/tab.dart';

import '../../models/box.dart';

class TabBloc extends Bloc<TabEvent, Box> {
  TabBloc() : super(Box.NEW) {
    on<TabUpdated>((event, emit) => emit(event.tab));
  }
}
