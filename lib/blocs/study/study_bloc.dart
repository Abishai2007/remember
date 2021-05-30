import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../services/study_service.dart';
import 'study.dart';

class StudyBloc extends Bloc<StudyEvent, StudyState> {
  StudyBloc() : super(null);

  @override
  Stream<StudyState> mapEventToState(StudyEvent event) async* {
    if (event is StudyStarted) {
      yield StudyState(StudyService().passageToLines(event.verse.passage));
    } else if (event is Obfuscated) {
      yield Obfuscation(state.lines,
          obfuscated: StudyService().obfuscate(
              state.lines, StudyService().linesToMarked(state.lines)),
          revealed: StudyService().linesToMarked(state.lines));
    }
  }
}
