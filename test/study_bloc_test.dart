import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}

class MockTtsService extends Mock implements TtsService {}

class MockFlashcardBloc extends Mock implements FlashcardBloc {}

void main() {
  late StudyBloc studyBloc;
  late FlashcardBloc flashcardBloc;
  late Verse testVerse;
  late List<List<String>> testLines;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(const Locale('en'));
    flashcardBloc = MockFlashcardBloc();
    when(() => flashcardBloc.stream).thenAnswer((_) => NeverStream());
    when(() => flashcardBloc.state).thenReturn(const FlashcardLoadInProgress());
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
    I.registerSingleton<CurrentAccount>(CurrentAccount());
    final ttsService = MockTtsService();
    when(() => ttsService.speakText(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => ttsService.stop()).thenAnswer((_) async {});
    I.registerSingleton<TtsService>(ttsService);
    testVerse =
        Verse('aref', 'aword bword cword', id: 1, modified: 0, accountId: 1);
    testLines = [
      ['aword ', 'bword ', 'cword'],
    ];
  });

  setUp(() {
    studyBloc = StudyBloc(flashcardBloc: flashcardBloc);
  });

  group('Typing', () {
    blocTest<StudyBloc, StudyState>(
      'emits Typing state after Typed event',
      build: () => studyBloc,
      act: (bloc) {
        bloc.add(StudyStarted(testVerse));
        bloc.add(const Typed());
        bloc.add(const Typed(letters: 'a'));
        bloc.add(const Typed(letters: 'x'));
        bloc.add(const Typed(letters: 'b'));
        // bloc.add(Typed(letters: 'b'));
      },
      expect: () => [
        Study(testVerse, testLines),
        Typing(
          testVerse,
          testLines,
          pos: const Pos(0, 2),
          placeholders: const Pos(0, 2),
          nextWord: 'aword ',
        ),
        Typing(
          testVerse,
          testLines,
          pos: const Pos(0, 2),
          placeholders: const Pos(0, 2),
          revealed: const Pos(0, 0),
          letters: 'a',
          isCorrect: true,
          nextWord: 'bword ',
          countRight: 1,
        ),
        Typing(
          testVerse,
          testLines,
          pos: const Pos(0, 2),
          placeholders: const Pos(0, 2),
          revealed: const Pos(0, 0),
          letters: 'x',
          isCorrect: false,
          nextWord: 'bword ',
          countWrong: 1,
          countRight: 1,
        ),
        Typing(
          testVerse,
          testLines,
          pos: const Pos(0, 2),
          placeholders: const Pos(0, 2),
          revealed: const Pos(0, 1),
          letters: 'b',
          isCorrect: true,
          nextWord: 'cword',
          countWrong: 1,
          countRight: 2,
        ),
      ],
    );
  });

  group('Obfuscating', () {
    blocTest<StudyBloc, StudyState>(
      'emits Typing state after Typed event',
      build: () => studyBloc,
      act: (bloc) {
        bloc.add(StudyStarted(testVerse));
        bloc.add(const Obfuscated());
        bloc.add(const Revealed(Pos(0, 0)));
        bloc.add(const Obfuscated());
        bloc.add(const Obfuscated());
        bloc.add(const Obfuscated());
        bloc.add(const Revealed(Pos(0, 0)));
        bloc.add(const Obfuscated());
      },
      expect: () => [
        Study(testVerse, testLines),
        isA<Obfuscation>().having(
            (o) => o.obfuscated[0].where((value) => value),
            'obfuscated',
            hasLength(1)),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(1))
            .having((o) => o.revealed[0].where((value) => value), 'revealed',
                hasLength(1)),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(1))
            .having((o) => o.revealed[0].where((value) => value), 'revealed',
                hasLength(0)),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(2))
            .having((o) => o.isComplete, 'isComplete', false),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(3))
            .having((o) => o.isComplete, 'isComplete', true),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(3))
            .having((o) => o.revealed[0].where((value) => value), 'revealed',
                hasLength(1))
            .having((o) => o.isComplete, 'isComplete', false),
        isA<Obfuscation>()
            .having((o) => o.obfuscated[0].where((value) => value),
                'obfuscated', hasLength(3))
            .having((o) => o.isComplete, 'isComplete', true),
      ],
    );
  });

  group('Puzzle', () {
    blocTest<StudyBloc, StudyState>(
      'emits Puzzle state after Puzzled event',
      build: () => studyBloc,
      act: (bloc) {
        bloc.add(StudyStarted(testVerse));
        bloc.add(const Puzzled(true));
        bloc.add(const Puzzled(false));
      },
      expect: () => [
        Study(testVerse, testLines),
        isA<Puzzle>().having((p) => p.choice, 'choice', isNotNull),
        isA<Puzzle>()
            .having((p) => p.choice, 'choice', isNotNull)
            .having((p) => p.countWrong, 'countWrong', 1),
      ],
    );
  });
}
