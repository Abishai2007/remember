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
    } else if (event is Advanced) {
      yield* mapAdvancedToState(event);
    } else if (event is Retracted) {
      yield* mapRetractedToState(event);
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
          final pos = service.advanceByWord(_state.words, _state.pos);
          final choice = service.puzzle(_state.words, pos);
          yield _state.copyWith(pos: pos, choice: choice);
        } on OutOfWordsException {
          yield StudyState(_state.verse, words: _state.words);
        }
      }
    } else {
      final pos = Pos(0, 0);
      yield Puzzle(_state.verse,
          words: _state.words,
          pos: pos,
          choice: service.puzzle(_state.words, pos));
    }
  }

  Stream<StudyState> mapAdvancedToState(Advanced event) async* {
    final _state = state;
    if (_state is LineUp) {
      try {
        final revealed = event.byLine
            ? service.advanceByLine(_state.words, _state.revealed)
            : service.advanceByWord(_state.words, _state.revealed);
        var pos = _state.pos;
        if (revealed.line == _state.pos.line) {
          pos = service.advanceByLine(_state.words, _state.pos);
        }
        yield _state.copyWith(revealed: revealed, pos: pos);
      } on OutOfWordsException {
        yield _state.copyWith(isComplete: true);
      }
    } else {
      yield LineUp(
        _state.verse,
        words: _state.words,
        revealed: Pos(0, -1),
        pos: Pos(0, _state.words[0].length - 1),
      );
    }
  }

  Stream<StudyState> mapRetractedToState(Retracted event) async* {
    final _state = state;
    if (_state is LineUp) {
      final revealed = service.retract(_state.words, _state.revealed);
      var pos = _state.pos;
      yield _state.copyWith(revealed: revealed, pos: pos);
    }
  }
}
