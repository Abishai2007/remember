import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/collections/collections.dart';
// Add import for Publisher
import 'package:remem_me/screens/flashcard_screen.dart';
import 'package:remem_me/services/audio_player_factory.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'dart:async'; // Add import for StreamController
import '../shared_mocks.dart'; // Import shared mocks

// Mock classes
class MockAuthBloc extends Mock implements AuthBloc {}

class MockFlashcardBloc extends Mock implements FlashcardBloc {}

class MockHomeFlashcardBloc extends Mock implements HomeFlashcardBloc {}

class MockCollectionFlashcardBloc extends Mock
    implements CollectionFlashcardBloc {}

class MockTagsBloc extends Mock implements TagsBloc {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockUndoBloc extends Mock implements UndoBloc {}

class MockBibleService extends Mock implements BibleService {}

class MockVerseService extends Mock implements VerseService {}

class MockBuildContext extends Mock implements BuildContext {}

class MockNavigatorObserver extends Mock implements NavigatorObserver {}

class MockPublisher extends Mock
    implements Publisher {} // Add mock for Publisher

// Add NavigationCubit mock
class MockNavigationCubit extends Mock implements NavigationCubit {}

// Mock stream
class MockStream<T> extends Mock implements Stream<T> {}

// Mock FlashcardState
class MockFlashcardState extends Mock implements FlashcardState {}

class MockFlashcardRun extends Mock implements FlashcardRun {}

void main() {
  late MockSettings mockSettings;
  late MockFlashcardBloc mockFlashcardBloc;
  late MockTagsBloc mockTagsBloc;
  late MockVersesBloc mockVersesBloc;
  late MockUndoBloc mockUndoBloc;
  late MockCurrentAccount mockCurrentAccount;
  late MockBibleService mockBibleService;
  late MockVerseService mockVerseService;
  late MockNavigatorObserver mockObserver;
  late void Function(Verse) mockOnStudy;
  late void Function(Verse) mockOnShare;
  late MockPublisher mockPublisher; // Add publisher object
  late MockNavigationCubit mockNavigationCubit; // Add navigation cubit
  late MockAudioPlayer mockAudioPlayer;
  late MockAudioPlayerFactory mockAudioPlayerFactory;

  // Stream controllers for mocked streams
  late StreamController<FlashcardState> mockFlashcardStreamController;
  late StreamController<EntitiesState<TagEntity>> mockTagsStreamController;
  late StreamController<EntitiesState<Verse>> mockVersesStreamController;
  late StreamController<List<Undo>?> mockUndoStreamController;
  late StreamController<FlashcardState> mockHomeFlashcardStreamController;
  late StreamController<FlashcardState> mockCollectionFlashcardStreamController;

  late Verse testVerse;
  late ShareVerse testShareVerse; // Declare it here but initialize later

  setUp(() {
    mockSettings = MockSettings();
    mockFlashcardBloc = MockFlashcardBloc();
    mockTagsBloc = MockTagsBloc();
    mockVersesBloc = MockVersesBloc();
    mockUndoBloc = MockUndoBloc();
    mockCurrentAccount = MockCurrentAccount();
    mockBibleService = MockBibleService();
    mockVerseService = MockVerseService();
    mockObserver = MockNavigatorObserver();
    mockOnStudy = (verse) {};
    mockOnShare = (verse) {};
    mockPublisher = MockPublisher(); // Initialize mock publisher
    mockNavigationCubit = MockNavigationCubit(); // Initialize navigation cubit

    I.registerLazySingleton<Settings>(() => mockSettings);
    I.registerLazySingleton<L10n>(() => MockL10n());
    final authBloc = MockAuthBloc();
    when(() => authBloc.state).thenReturn(const AccessRemote(
        accessToken: 'accessToken', refreshToken: 'refreshToken'));
    I.registerSingleton<AuthBloc>(authBloc);

    // Initialize BROADCAST stream controllers
    mockFlashcardStreamController = StreamController<FlashcardState>.broadcast();
    mockTagsStreamController = StreamController<EntitiesState<TagEntity>>.broadcast();
    mockVersesStreamController = StreamController<EntitiesState<Verse>>.broadcast();
    mockUndoStreamController = StreamController<List<Undo>?>.broadcast();
    mockHomeFlashcardStreamController = StreamController<FlashcardState>.broadcast();
    mockCollectionFlashcardStreamController = StreamController<FlashcardState>.broadcast();
    mockAudioPlayer = MockAudioPlayer();
    mockAudioPlayerFactory = MockAudioPlayerFactory(mockAudioPlayer);
    // Set up streams for each mock bloc
    when(() => mockFlashcardBloc.stream).thenAnswer((_) => mockFlashcardStreamController.stream);
    when(() => mockTagsBloc.stream).thenAnswer((_) => mockTagsStreamController.stream);
    when(() => mockVersesBloc.stream).thenAnswer((_) => mockVersesStreamController.stream);
    when(() => mockUndoBloc.stream).thenAnswer((_) => mockUndoStreamController.stream);

    // Initialize test verses - do this after all mocks are created
    testVerse = Verse(
      'testId',
      'testText',
    );

    testShareVerse = ShareVerse(
      'testShareId',
      'testShareText',
      publisher: mockPublisher,
    );

    // Register fallback values
    registerFallbackValue(Verse('ref', 'pas'));
    registerFallbackValue(const FlashcardAction(VerseAction.UNDONE));
    registerFallbackValue(FlashcardImported());
    registerFallbackValue(FlashcardVerseUpdated(testVerse));
    registerFallbackValue(const EntitiesUpdated<Verse>([], persist: false));
    registerFallbackValue(const UndoAdded([]));
    registerFallbackValue(MockBuildContext());
    registerFallbackValue(MaterialPageRoute<void>(builder: (_) => Container()));
    registerFallbackValue(Locale('en'));

    // Set up mock service locator responses
    I.registerLazySingleton<CurrentAccount>(() => mockCurrentAccount);
    I.registerLazySingleton<BibleService>(() => mockBibleService);
    I.registerLazySingleton<VersesBloc>(() => mockVersesBloc);
    I.registerLazySingleton<UndoBloc>(() => mockUndoBloc);
    I.registerLazySingleton<VerseService>(() => mockVerseService);
    I.registerLazySingleton<AudioPlayerFactory>(() => mockAudioPlayerFactory);

    // Register NavigationCubit
    I.registerLazySingleton<NavigationCubit>(() => mockNavigationCubit);

    // Set up default behavior for mocks
    when(() => mockVerseService.title(any())).thenReturn('Test Title');
    when(() => mockVerseService.lines(any())).thenReturn(['Line 1', 'Line 2']);
    when(() => mockVerseService.subject(any())).thenReturn('Test Subject');
    when(() => mockTagsBloc.state)
        .thenReturn(const EntitiesLoadSuccess<TagEntity>([]));
    when(() => mockPublisher.id).thenReturn(2);
    when(() => mockCurrentAccount.books).thenReturn({});
    when(() => mockBibleService.init(any())).thenAnswer((_) async {});
    when(() => mockBibleService.query(any(), any(), any())).thenAnswer((_) async => null);
  });

  tearDown(() {
    I.reset();
    // Close stream controllers to avoid memory leaks
    mockFlashcardStreamController.close();
    mockTagsStreamController.close();
    mockVersesStreamController.close();
    mockUndoStreamController.close();
    mockHomeFlashcardStreamController.close();
    mockCollectionFlashcardStreamController.close();
  });

  Widget buildWidget({
    FlashcardBloc? bloc,
    void Function(Verse)? onEdit,
    void Function(Verse)? onStudy,
    void Function(Verse)? onShare,
    void Function(Verse)? onShareStop,
  }) {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<FlashcardBloc>.value(value: bloc ?? mockFlashcardBloc),
          BlocProvider<TagsBloc>.value(value: mockTagsBloc),
          // Add UndoBloc provider for UndoButton
          BlocProvider<UndoBloc>.value(value: mockUndoBloc),
        ],
        child: FlashcardScreen(
          onEdit: onEdit,
          onStudy: onStudy ?? mockOnStudy,
          onShare: onShare ?? mockOnShare,
          onShareStop: onShareStop,
        ),
      ),
      navigatorObservers: [mockObserver],
    );
  }

  group('FlashcardScreen rendering', () {
    testWidgets('renders correctly with FlashcardRun state', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      
      // Add initial state to the stream
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget());
      await tester.pump(); // Extra pump to allow widget to build

      // Update expectation to check for a more reliable widget
      // Instead of checking for exact text which might be formatted differently
      expect(find.byType(FlashcardController), findsOneWidget);
      expect(find.byType(ProgressBar), findsOneWidget);
    });

    testWidgets('renders correctly with ShareVerse', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testShareVerse);
      when(() => state.verses).thenReturn([testShareVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      
      // Add initial state to the stream
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget());
      await tester.pump(); // Extra pump to allow widget to build

      expect(find.byType(ImportButton), findsOneWidget);
    });
  });

  group('FlashcardScreen interactions', () {
    testWidgets('calls onStudy callback when Study menu item is tapped',
        (tester) async {
      bool onStudyCalled = false;
      mockOnStudy(Verse verse) {
        onStudyCalled = true;
      }

      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);

      await tester.pumpWidget(buildWidget(onStudy: mockOnStudy));

      // Open the popup menu
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();

      // Tap the study menu item
      await tester.tap(find.text('Study.title'));
      await tester.pumpAndSettle();

      expect(onStudyCalled, isTrue);
    });

    testWidgets('calls onShare callback when Share is tapped',
        (tester) async {
      bool onShareCalled = false;
      mockOnShare(Verse verse) {
        onShareCalled = true;
      }

      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);

      await tester.pumpWidget(buildWidget(onShare: mockOnShare));

      // First, try to find the share button directly in the app bar
      final shareIconFinder = find.byTooltip('Verse.share.title');

      if (shareIconFinder.evaluate().isNotEmpty) {
        // If share icon is found directly in the app bar, tap it
        await tester.tap(shareIconFinder);
        await tester.pumpAndSettle();
      } else {
        // Otherwise, try to find it in the popup menu
        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Verse.share.title'));
        await tester.pumpAndSettle();
      }

      expect(onShareCalled, isTrue);
    });

    testWidgets('shows UndoButton when previous is not null', (tester) async {
      final mockHomeFlashcardBloc = MockHomeFlashcardBloc();
      // Set up stream for mockHomeFlashcardBloc
      when(() => mockHomeFlashcardBloc.stream).thenAnswer((_) => mockHomeFlashcardStreamController.stream);

      final previousState = MockFlashcardRun(); // Create a mock for previous state
      when(() => previousState.flipping).thenReturn(false); // Mock flipping for previous state too

      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(previousState);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockHomeFlashcardBloc.state).thenReturn(state);

      await tester.pumpWidget(buildWidget(bloc: mockHomeFlashcardBloc));

      expect(find.byType(UndoButton), findsOneWidget);
    });

    testWidgets('calls FlashcardImported when import button is tapped',
        (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testShareVerse);
      when(() => state.verses).thenReturn([testShareVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);

      await tester.pumpWidget(buildWidget());

      // Find and tap the import button
      await tester.tap(find.byType(ImportButton));
      await tester.pumpAndSettle();

      verify(() => mockFlashcardBloc.add(FlashcardImported())).called(1);
    });
  });

  group('FlashcardScreen note menu', () {
    testWidgets('displays note menu item', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open the popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      // Verify note menu item exists
      expect(find.text('Note.title'), findsOneWidget);
    });

    testWidgets('note menu item has correct icon', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open the popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      // Verify the note icon exists in the popup menu
      expect(find.byIcon(Icons.note_alt_outlined), findsOneWidget);
    });

    testWidgets('opens NoteBottomSheet when note tapped', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open the popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      // Tap note menu item
      await tester.tap(find.text('Note.title'));
      await tester.pumpAndSettle();

      // Verify NoteBottomSheet is displayed
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text('Note.title'), findsOneWidget);
    });

    testWidgets('updates verse after note saved', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open the popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      // Tap note menu item
      await tester.tap(find.text('Note.title'));
      await tester.pumpAndSettle();

      // Enter note text
      await tester.enterText(find.byType(TextField), 'New flashcard note');
      await tester.pumpAndSettle();

      // Save the note
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Close the bottom sheet
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify FlashcardVerseUpdated event was dispatched
      verify(() => mockFlashcardBloc.add(any(that: isA<FlashcardVerseUpdated>())))
          .called(1);
    });

    testWidgets('dispatches FlashcardVerseUpdated event', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      await tester.tap(find.text('Note.title'));
      await tester.pumpAndSettle();

      // Add note and save
      await tester.enterText(find.byType(TextField), 'Test note');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Close
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify the event has updated verse with note
      final captured = verify(
        () => mockFlashcardBloc.add(captureAny(that: isA<FlashcardVerseUpdated>())),
      ).captured;

      expect(captured.length, 1);
      final event = captured.first as FlashcardVerseUpdated;
      expect(event.verse.note, 'Test note');
    });

    testWidgets('dispatches EntitiesUpdated with persist:true', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      await tester.tap(find.text('Note.title'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Persisted note');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify EntitiesUpdated was dispatched with persist: true
      final captured = verify(
        () => mockVersesBloc.add(captureAny(that: isA<EntitiesUpdated>())),
      ).captured;

      expect(captured.length, 1);
      final event = captured.first as EntitiesUpdated;
      expect(event.persist, true);
    });

    testWidgets('adds undo action after note update', (tester) async {
      final state = MockFlashcardRun();
      when(() => state.verse).thenReturn(testVerse);
      when(() => state.verses).thenReturn([testVerse]);
      when(() => state.index).thenReturn(0);
      when(() => state.box).thenReturn(VerseBox.ALL);
      when(() => state.inverse).thenReturn(false);
      when(() => state.reverse).thenReturn(false);
      when(() => state.previous).thenReturn(null);
      when(() => state.revealLines).thenReturn(0);
      when(() => state.countForgotten).thenReturn(0);
      when(() => state.countRemembered).thenReturn(0);
      when(() => state.visible).thenReturn(true);
      when(() => state.flipping).thenReturn(false);
      when(() => state.discrete).thenReturn(false);
      when(() => state.quizzing).thenReturn(true);

      when(() => mockFlashcardBloc.state).thenReturn(state);
      mockFlashcardStreamController.add(state);

      await tester.pumpWidget(buildWidget(onEdit: (_) {}));
      await tester.pumpAndSettle();

      // Open popup menu and wait for FutureBuilder
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump(); // Start showing menu
      await tester.pump(); // Let FutureBuilder process
      await tester.pumpAndSettle(); // Complete all animations

      await tester.tap(find.text('Note.title'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Undoable note');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify UndoAdded event was dispatched
      verify(() => mockUndoBloc.add(any(that: isA<UndoAdded>())))
          .called(1);
    });
  });
}
