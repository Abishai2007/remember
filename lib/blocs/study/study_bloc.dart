import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/models/study/advance_exception.dart';
import 'package:remem_me/models/study/study.dart';

import '../../services/study_service.dart';
import 'study.dart';

class StudyBloc extends Bloc<StudyEvent, StudyState> {
  final service = StudyService();

  StudyBloc() : super(null);

  @override
  Stream<StudyState> mapEventToState(StudyEvent event) async* {
    if (event is StudyStarted) {
      yield* mapStudyStartedToState(event);
    } else if (event is Obfuscated) {
      yield* mapObfuscatedToState(event);
    } else if (event is Revealed) {
      yield* mapRevealedToState(event);
    } else if (event is Puzzled) {
      yield* mapPuzzledToState(event);
    }
  }

  Stream<StudyState> mapStudyStartedToState(StudyStarted event) async* {
    if (event.verse != null) {
      yield StudyState(event.verse);
    } else {
      yield StudyState(state.verse, words: state.words);
    }
  }

  Stream<StudyState> mapObfuscatedToState(Obfuscated event) async* {
    final _state = state;
    if (_state is Obfuscation) {
      final obfuscated = service.obfuscate(_state.words, _state.obfuscated);
      yield _state.copyWith(
          obfuscated: service.obfuscate(_state.words, _state.obfuscated),
          revealed: service.wordsToMarks(_state.words),
          isComplete: service.countWords(_state.words) ==
              service.countMarks(obfuscated));
    } else {
      yield Obfuscation(_state.verse, _state.words,
          obfuscated: service.obfuscate(
              _state.words, service.wordsToMarks(_state.words)),
          revealed: service.wordsToMarks(_state.words));
    }
  }

  Stream<StudyState> mapRevealedToState(Revealed event) async* {
    final _state = state;
    if (_state is Obfuscation) {
      final revealed = service.reveal(_state.revealed, event.pos);
      yield _state.copyWith(revealed: revealed);
    }
  }

  Stream<StudyState> mapPuzzledToState(Puzzled event) async* {
    final _state = state;
    if (_state is Puzzle) {
      if (event.isCorrect) {
        try {
          final pos = service.advance(_state.words, _state.pos);
          final choice = service.puzzle(_state.words, pos);
          yield _state.copyWith(pos: pos, choice: choice);
        } on OutOfWordsException {
          yield StudyState(_state.verse, words: _state.words);
        }
      }
    } else {
      final pos = Pos(0,0);
      yield Puzzle(_state.verse,
          words: _state.words,
          pos: pos,
          choice: service.puzzle(_state.words, pos));
    }
  }
}
