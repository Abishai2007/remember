import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

// Mock dependencies - following box_fab_test.dart pattern
class MockTabBloc extends Mock implements TabBloc {}
class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}
class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}
class MockOrderedVersesKnownBloc extends Mock implements OrderedVersesKnownBloc {}
class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}
class MockScoresBloc extends Mock implements ScoresBloc {}
class MockFlashcardBloc extends Mock implements FlashcardBloc {}
class MockSelectionBloc extends Mock implements SelectionBloc {}
class MockNavigationCubit extends Mock implements NavigationCubit {}
class MockL10n extends Mock implements L10n {}
class MockSettings extends Mock implements Settings {}
class MockCurrentAccount extends Mock implements CurrentAccount {}

void main() {
  late MockSettings settings;
  late TabBloc tabBloc;
  late NavigationCubit nav;
  late FlashcardBloc flashcardBloc;
  late SelectionBloc selectionBloc;
  late MockOrderedVersesDueBloc versesDueBloc;
  late MockOrderedVersesKnownBloc versesKnownBloc;

  setUpAll(() {
    registerFallbackValue(const FlashcardInitiated(0));
    registerFallbackValue(HomePath());
  });

  setUp(() {
    settings = MockSettings();
    when(() => settings.deviceId).thenReturn(1);
    I.registerSingleton<Settings>(settings);

    final currentAccount = MockCurrentAccount();
    when(() => currentAccount.id).thenReturn(1);
    when(() => currentAccount.inverseLimit).thenReturn(5);
    when(() => currentAccount.reviewBatch).thenReturn(0);
    I.registerSingleton<CurrentAccount>(currentAccount);

    tabBloc = MockTabBloc();
    when(() => tabBloc.stream).thenAnswer((_) => NeverStream());
    when(() => tabBloc.propagateStream).thenAnswer((_) => NeverStream());
    I.registerSingleton<TabBloc>(tabBloc);

    flashcardBloc = MockFlashcardBloc();
    when(() => flashcardBloc.stream).thenAnswer((_) => NeverStream());
    I.registerSingleton<FlashcardBloc>(flashcardBloc);

    selectionBloc = MockSelectionBloc();
    when(() => selectionBloc.state).thenReturn(const SelectionState({}));
    when(() => selectionBloc.stream).thenAnswer((_) => NeverStream());
    I.registerSingleton<SelectionBloc>(selectionBloc);

    nav = MockNavigationCubit();
    when(() => nav.stream).thenAnswer((_) => NeverStream());
    I.registerSingleton<NavigationCubit>(nav);

    final l10n = MockL10n();
    when(() => l10n.t8(any())).thenReturn('mocked translation');
    when(() => l10n.t8(any(), any())).thenReturn('mocked translation');
    I.registerSingleton<L10n>(l10n);

    versesDueBloc = MockOrderedVersesDueBloc();
    versesKnownBloc = MockOrderedVersesKnownBloc();
    I.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
    I.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    when(() => versesDueBloc.box).thenReturn(VerseBox.DUE);
    when(() => versesKnownBloc.box).thenReturn(VerseBox.KNOWN);

    final scoresBloc = MockScoresBloc();
    I.registerSingleton<ScoresBloc>(scoresBloc);
    when(() => scoresBloc.stream).thenAnswer((_) => NeverStream());
    when(() => scoresBloc.state)
        .thenReturn(const EntitiesLoadSuccess<ScoreEntity>([]));

    I.registerSingleton<ScoreService>(ScoreService());
    I.registerSingleton<DateService>(DateService());
  });

  tearDown(() {
    I.reset();
  });

  group('BoxFab FlashcardLoaded quizzing parameter', () {
    setUp(() {
      when(() => versesDueBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.DATE_ASC, _dueVerses));
      when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, _dueVerses),
          ]));
      when(() => versesKnownBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.LEVEL_ASC, _knownVerses));
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, _knownVerses),
          ]));
    });

    testWidgets('DUE box launches flashcards with quizzing=true', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('reviewBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      
      final capturedAdd = verify(() => flashcardBloc.add(captureAny())).captured;
      final flashcardLoaded = capturedAdd[0] as FlashcardLoaded;
      
      // This is the missing test from box_fab_test.dart - quizzing parameter
      expect(flashcardLoaded.quizzing, isTrue, reason: 'DUE box should launch with quizzing=true');
      expect(flashcardLoaded.verses, hasLength(2));
      expect(flashcardLoaded.box, VerseBox.DUE);
      expect(flashcardLoaded.inverse, isFalse);
    });

    testWidgets('KNOWN box inverse mode launches flashcards with quizzing=true', (tester) async {
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('inverseBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      
      final capturedAdd = verify(() => flashcardBloc.add(captureAny())).captured;
      final flashcardLoaded = capturedAdd[0] as FlashcardLoaded;
      
      // This is the missing test from box_fab_test.dart - quizzing parameter
      expect(flashcardLoaded.quizzing, isTrue, reason: 'KNOWN box should launch with quizzing=true (default)');
      expect(flashcardLoaded.verses, hasLength(2));
      expect(flashcardLoaded.box, VerseBox.KNOWN);
      expect(flashcardLoaded.inverse, isTrue);
    });
  });
}

List<Verse> _dueVerses = [
  Verse('due3', 'p3', id: 3, modified: 0, accountId: 1),
  Verse('due4', 'p4', id: 4, modified: 0, accountId: 1),
];
List<Verse> _knownVerses = [
  Verse('known5', 'p5', id: 5, modified: 0, accountId: 1),
  Verse('known6', 'p6', id: 6, modified: 0, accountId: 1),
];

Widget _boilerplate(Widget child) => MultiBlocProvider(providers: [
      BlocProvider<TabBloc>.value(value: I<TabBloc>()),
      BlocProvider<FlashcardBloc>.value(value: I<FlashcardBloc>()),
      BlocProvider<SelectionBloc>.value(value: I<SelectionBloc>()),
      BlocProvider<NavigationCubit>.value(value: I<NavigationCubit>()),
      BlocProvider<ScoresBloc>.value(value: I<ScoresBloc>()),
    ], child: MaterialApp(home: Scaffold(body: child)));