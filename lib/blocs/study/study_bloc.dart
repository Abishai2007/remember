import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/study/out_of_words_exception.dart';
import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../../services/study_service.dart';
import 'study.dart';

class Hints {
  bool placeholders = true;
  bool initials = true;
}

class StudyBloc extends Bloc<StudyEvent, StudyState> {
  final _service = StudyService();
  final _hints = Map<String, Hints>();
  final _ttsKey = 'study';
  String? _ttsPending;
  String? _ttsSpeaking;

  StudyBloc() : super(NoStudy()) {
    on<StudyEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (StudyState result) => result),
        transformer: sequential()); // process events sequentially

    TtsService().registerCancelHandler(_ttsKey, () async {
      if (_ttsPending != null) {
        _ttsSpeaking = _ttsPending;
        _ttsPending = null;
        await TtsService().speakText(
            _ttsKey, _ttsSpeaking!, L10n.toLocale(inject.get<CurrentAccount>().language));
      }
    });
    TtsService().registerCompleteHandler(_ttsKey, () async {
      _ttsSpeaking = null;
    });
  }

  Stream<StudyState> mapEventToState(StudyEvent event) async* {
    if (event is StudyStarted) {
      yield* mapStudyStartedToState(event);
    } else if (event is Obfuscated) {
      yield* mapObfuscatedToState(event);
    } else if (event is Revealed) {
      yield* mapRevealedToState(event);
    } else if (event is Puzzled) {
      yield* mapPuzzledToState(event);
    } else if (event is LinedUp) {
      yield* mapLinedUpToState(event);
    } else if (event is Typed) {
      yield* mapTypedToState(event);
    } else if (event is Retracted) {
      yield* mapRetractedToState(event);
    } else if (event is StudyHinted) {
      yield* mapHintedToState(event);
    }
  }

  Stream<StudyState> mapStudyStartedToState(StudyStarted event) async* {
    if (event.verse != null) {
      _resetHints();
      final lines = VerseService().words(event.verse!);
      yield Study(event.verse!, lines: lines, pos: TextService().lastPos(lines));
    } else {
      final _state = state as Study;
      if (_state is LineUp) {
        if (_state is Typing) {
          _hints['typing']!.placeholders = _state.hasPlaceholders;
        } else {
          _hints['line_up']!.placeholders = _state.hasPlaceholders;
          _hints['line_up']!.initials = _state.hasInitials;
        }
      }
      yield Study(_state.verse, lines: _state.lines);
    }
  }

  void _resetHints() {
    _hints['typing'] = Hints();
    _hints['line_up'] = Hints();
  }

  Stream<StudyState> mapObfuscatedToState(Obfuscated event) async* {
    final _state = state as Study;
    if (_state is Obfuscation) {
      final obfuscated = _service.obfuscate(_state.lines!, _state.obfuscated!);
      yield _state.copyWith(
          obfuscated: _service.obfuscate(_state.lines!, _state.obfuscated!),
          revealed: TextService().wordsToMarks(_state.lines!),
          isComplete: TextService().countWordsOfRows(_state.lines!) ==
              TextService().countMarks(obfuscated));
    } else {
      yield Obfuscation(_state.verse, _state.lines,
          obfuscated: _service.obfuscate(
              _state.lines!, TextService().wordsToMarks(_state.lines!)),
          revealed: TextService().wordsToMarks(_state.lines!));
    }
  }

  Stream<StudyState> mapRevealedToState(Revealed event) async* {
    final _state = state as Study;
    _speak(TextService().wordsToText(_state.lines!, event.pos, false));
    if (_state is Obfuscation) {
      final revealed = _service.reveal(_state.revealed!, event.pos);
      yield _state.copyWith(revealed: revealed);
    }
  }

  Stream<StudyState> mapPuzzledToState(Puzzled event) async* {
    final _state = state as Study;
    final puzzleSize = Settings().getInt(Settings.STUDY_PUZZLE_SIZE) ?? 5;
    if (_state is Puzzle) {
      if (event.isCorrect!) {
        try {
          final pos = _service.advanceByWord(_state.lines!, _state.pos);
          _speak(TextService().wordsToText(_state.lines!, pos, false));
          final nextPos = _service.advanceByWord(_state.lines!, pos);
          final choice = _service.puzzle(_state.lines!, nextPos, puzzleSize);
          yield _state.copyWith(pos: pos, choice: choice);
        } on OutOfWordsException {
          yield Study(_state.verse, lines: _state.lines);
        }
      }
    } else {
      yield Puzzle(_state.verse,
          words: _state.lines,
          pos: Pos(0, -1),
          choice: _service.puzzle(_state.lines!, Pos(0, 0), puzzleSize));
    }
  }

  Stream<StudyState> mapLinedUpToState(LinedUp event) async* {
    final _state = state as Study;
    if (_state is LineUp) {
      try {
        var revealed = _service.advanceByWord(_state.lines!, _state.revealed!);
        _speak(
            TextService().wordsToText(_state.lines!, revealed, event.byLine!));
        if (event.byLine!) {
          revealed = _service.advanceByLine(_state.lines!, _state.revealed!);
        }
        var pos = _service.lookAhead(_state.lines!, revealed);
        yield _state.copyWith(revealed: revealed, pos: pos);
      } on OutOfWordsException {
        yield _state.copyWith(revealed: _state.pos, isComplete: true);
      }
    } else {
      yield LineUp(
        _state.verse,
        lines: _state.lines,
        revealed: Pos(0, -1),
        pos: Pos(0, _state.lines![0].length - 1),
        hasPlaceholders: _hints['line_up']!.placeholders,
        hasInitials: _hints['line_up']!.initials,
      );
    }
  }

  Stream<StudyState> mapRetractedToState(Retracted event) async* {
    final _state = state as Study;
    if (_state is LineUp) {
      final revealed = _service.retractLine(_state.lines, _state.revealed!);
      if (_state is Typing) {
        final nextPos = _service.advanceByWord(_state.lines!, revealed);
        yield _state.copyWith(
          pos: nextPos,
          revealed: revealed,
          nextWord: _state.lines![nextPos.line][nextPos.word],
          hasInitials: false,
          isComplete: false,
          nullValues: ['isCorrect', 'letters'],
        );
      } else {
        var pos = _service.lookAhead(_state.lines!, revealed);
        yield _state.copyWith(revealed: revealed, pos: pos, isComplete: false);
      }
    }
  }

  Stream<StudyState> mapHintedToState(StudyHinted event) async* {
    final _state = state as Study;
    if (_state is LineUp) {
      yield _state.copyWith(
          hasPlaceholders: event.hasPlaceholders,
          hasInitials: event.hasInitials);
    }
  }

  Stream<StudyState> mapTypedToState(Typed event) async* {
    final _state = state as Study;
    if (_state is Typing) {
      if (TextService().startsWith(_state.nextWord!, event.letters!)) {
        _speak(_state.nextWord!);
        try {
          final nextPos = _service.advanceByWord(_state.lines!, _state.pos);
          yield _state.copyWith(
            isCorrect: true,
            pos: nextPos,
            revealed: _state.pos,
            letters: event.letters,
            nextWord: _state.lines![nextPos.line][nextPos.word],
            hasInitials: false,
          );
        } on OutOfWordsException {
          yield _state.copyWith(revealed: _state.pos, isComplete: true);
        }
      } else {
        yield _state.copyWith(letters: event.letters, isCorrect: false);
      }
    } else {
      final pos = Pos(0, 0);
      final nextWord = _state.lines![pos.line][pos.word];
      yield Typing(
        _state.verse,
        lines: _state.lines,
        pos: Pos(0, 0),
        revealed: Pos(0, -1),
        nextWord: nextWord,
        hasPlaceholders: _hints['typing']!.placeholders,
        hasInitials: false,
      );
    }
  }

  _speak(String text) async {
    final isSpeechOn = Settings().getBool(Settings.STUDY_SPEECH_ON) ?? true;
    if (isSpeechOn) {
      if (_ttsSpeaking == null) {
        _ttsSpeaking = text;
        await TtsService()
            .speakText(_ttsKey, text, L10n.toLocale(inject.get<CurrentAccount>().language));
      } else {
        _ttsPending = text;
        await TtsService().stop();
      }
    }
  }
}
