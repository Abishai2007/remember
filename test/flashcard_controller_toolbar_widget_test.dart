import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/flashcard/flashcard_controller.dart';
import 'package:remem_me/widgets/flashcard/flashcard_toolbar.dart';
import 'package:remem_me/services/audio_player_factory.dart';
import 'package:repository/repository.dart';
import 'shared_mocks.dart';

// Mock dependencies
class MockFlashcardBloc extends Mock implements FlashcardBloc {}

void main() {
  late MockFlashcardBloc mockBloc;
  late MockSettings mockSettings;
  late MockL10n mockL10n;
  late MockCurrentAccount mockCurrentAccount;
  late MockAudioPlayerFactory mockAudioPlayerFactory;
  late MockAudioPlayer mockAudioPlayer;
  late Verse testVerse;

  setUp(() {
    mockBloc = MockFlashcardBloc();
    mockSettings = MockSettings();
    mockL10n = MockL10n();
    mockCurrentAccount = MockCurrentAccount();
    mockAudioPlayer = MockAudioPlayer();
    mockAudioPlayerFactory = MockAudioPlayerFactory(mockAudioPlayer);

    // Register all required dependencies
    I.registerLazySingleton<Settings>(() => mockSettings);
    I.registerLazySingleton<L10n>(() => mockL10n);
    I.registerLazySingleton<CurrentAccount>(() => mockCurrentAccount);
    I.registerLazySingleton<AudioPlayerFactory>(() => mockAudioPlayerFactory);

    // Setup additional mocks for missing properties
    when(() => mockCurrentAccount.books).thenReturn({});

    testVerse = Verse('Test Reference', 'Test Passage', id: 123);
  });

  tearDown(() {
    I.reset();
  });

  group('FlashcardController Toolbar Selection based on quizzing logic', () {
    Widget createTestWidget(FlashcardRun state) {
      when(() => mockBloc.state).thenReturn(state);
      when(() => mockBloc.stream).thenAnswer((_) => Stream.value(state));

      return MaterialApp(
        home: Material(
          child: FlashcardController(
            bloc: mockBloc,
            state: state,
          ),
        ),
      );
    }

    testWidgets('shows FlipToolbar when reverse=false (regardless of quizzing)', (WidgetTester tester) async {
      final state = FlashcardRun(
        verses: [testVerse],
        index: 0,
        inverse: false,
        reverse: false,
        quizzing: true,
        box: VerseBox.DUE,
      );

      await tester.pumpWidget(createTestWidget(state));
      
      // Should show FlipToolbar because reverse=false
      expect(find.byType(FlipToolbar), findsOneWidget);
      expect(find.byType(CommitToolbar), findsNothing);
      expect(find.byType(ReviewToolbar), findsNothing);
    });

    testWidgets('shows FlipToolbar when reverse=true && quizzing=false', (WidgetTester tester) async {
      final state = FlashcardRun(
        verses: [testVerse],
        index: 0,
        inverse: true,
        reverse: true,
        quizzing: false,
        box: VerseBox.DUE,
      );

      await tester.pumpWidget(createTestWidget(state));
      
      // Should show FlipToolbar because !state.reverse || !state.quizzing => !true || !false => false || true => true
      expect(find.byType(FlipToolbar), findsOneWidget);
      expect(find.byType(CommitToolbar), findsNothing);
      expect(find.byType(ReviewToolbar), findsNothing);
    });

    testWidgets('shows CommitToolbar when reverse=true && quizzing=true && box=NEW', (WidgetTester tester) async {
      final state = FlashcardRun(
        verses: [testVerse],
        index: 0,
        inverse: false,
        reverse: true,
        quizzing: true,
        box: VerseBox.NEW,
      );

      await tester.pumpWidget(createTestWidget(state));
      
      // Should show CommitToolbar because reverse=true && quizzing=true && box=NEW
      expect(find.byType(FlipToolbar), findsNothing);
      expect(find.byType(CommitToolbar), findsOneWidget);
      expect(find.byType(ReviewToolbar), findsNothing);
    });

    testWidgets('shows ReviewToolbar when reverse=true && quizzing=true && box=DUE', (WidgetTester tester) async {
      final state = FlashcardRun(
        verses: [testVerse],
        index: 0,
        inverse: false,
        reverse: true,
        quizzing: true,
        box: VerseBox.DUE,
      );

      await tester.pumpWidget(createTestWidget(state));
      
      // Should show ReviewToolbar because reverse=true && quizzing=true && box!=NEW
      expect(find.byType(FlipToolbar), findsNothing);
      expect(find.byType(CommitToolbar), findsNothing);
      expect(find.byType(ReviewToolbar), findsOneWidget);
    });
  });
}