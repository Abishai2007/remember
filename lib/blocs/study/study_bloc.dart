import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/blocs/study/study.dart';

import '../../models/box.dart';
class StudyBloc extends Bloc<StudyEvent, Box> {
  StudyBloc() : super(null);

  @override
  Stream<Box> mapEventToState(StudyEvent event) async* {
    if (event is StudyUpdated) {
      yield event.study;
    }
  }
}
