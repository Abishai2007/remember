import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockTabBloc extends Mock implements TabBloc {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}

class MockScoresBloc extends Mock implements ScoresBloc {}

class MockFlashcardBloc extends Mock implements FlashcardBloc {}

class MockSelectionBloc extends Mock implements SelectionBloc {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockL10n extends Mock implements L10n {}

class MockSettings extends Mock implements Settings {}

class MockBox extends Mock implements Box<String> {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockTtsHandler extends Mock implements TtsHandler {}

void main() {
  late MockSettings settings;
  late TabBloc tabBloc;
  late NavigationCubit nav;
  late FlashcardBloc flashcardBloc;
  late SelectionBloc selectionBloc;
  late MockOrderedVersesNewBloc versesNewBloc;
  late MockOrderedVersesDueBloc versesDueBloc;
  late MockOrderedVersesKnownBloc versesKnownBloc;
  late MockOrderedVersesAllBloc versesAllBloc;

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

    versesNewBloc = MockOrderedVersesNewBloc();
    versesDueBloc = MockOrderedVersesDueBloc();
    versesKnownBloc = MockOrderedVersesKnownBloc();
    versesAllBloc = MockOrderedVersesAllBloc();
    I.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
    I.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
    I.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    I.registerSingleton<OrderedVersesAllBloc>(versesAllBloc);
    when(() => versesNewBloc.box).thenReturn(VerseBox.NEW);
    when(() => versesDueBloc.box).thenReturn(VerseBox.DUE);
    when(() => versesKnownBloc.box).thenReturn(VerseBox.KNOWN);
    when(() => versesAllBloc.box).thenReturn(VerseBox.ALL);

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

  group('BoxFab actions', () {
    setUp(() {
      when(() => versesNewBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.CANON_ASC, _newVerses));
      when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, _newVerses),
          ]));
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
      when(() => versesAllBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.RANDOM, _allVerses));
      when(() => versesAllBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, _allVerses),
          ]));
    });

    testWidgets('Navigates to verse editor when pressed', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.NEW));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('addBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => nav.go(HomeCreatePath())).called(1);
    });

    testWidgets('Launches flashcards with all verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('reviewBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      final capturedAdd =
          verify(() => flashcardBloc.add(captureAny())).captured;
      final flashcardLoaded = capturedAdd[0] as FlashcardLoaded;
      expect(flashcardLoaded.verses, hasLength(2));
      expect(flashcardLoaded.box, VerseBox.DUE);
      expect(flashcardLoaded.inverse, isFalse);
      verify(() => nav.go(HomeFlashcardPath(id: 3), propagates: false))
          .called(1);
    });

    testWidgets('Launches flashcards with single selected verse starts from it',
        (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      when(() => selectionBloc.state)
          .thenReturn(SelectionState({4: _dueVerses[1]}));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('reviewBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      final captured =
          verify(() => flashcardBloc.add(captureAny())).captured.first;
      expect(captured, isA<FlashcardLoaded>());
      final loaded = captured as FlashcardLoaded;
      expect(loaded.verses, hasLength(2));
      expect(loaded.index, equals(1));
      expect(loaded.verses[loaded.index].id, equals(4));
      verify(() => nav.go(HomeFlashcardPath(id: 4), propagates: false))
          .called(1);
    });

    testWidgets('Launches inverse flashcards with all verses', (tester) async {
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('inverseBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      final capturedAdd =
          verify(() => flashcardBloc.add(captureAny())).captured;
      final flashcardLoaded = capturedAdd[0] as FlashcardLoaded;
      expect(flashcardLoaded.verses, hasLength(2));
      expect(flashcardLoaded.box, VerseBox.KNOWN);
      expect(flashcardLoaded.inverse, isTrue);
      expect(flashcardLoaded.index, equals(0));
      expect(
        _knownVerses.map((v) => v.id),
        contains(flashcardLoaded.verses[0].id),
      );
      verify(() =>
              nav.go(HomeFlashcardPath(id: flashcardLoaded.verses[0].id),
                  propagates: any(named: 'propagates')))
          .called(1);
    });

    testWidgets(
        'Inverse review without selection samples from all verses, not just first N',
        (tester) async {
      // 10 verses with inverseLimit=5: old behavior shuffled all 10 then took 5
      // (random sample). Bug: batchWindow takes first 5 deterministically.
      final manyKnownVerses = List.generate(
          10, (i) => Verse('k$i', 'p$i', id: 100 + i, modified: 0, accountId: 1));
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => versesKnownBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.LEVEL_ASC, manyKnownVerses));
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, manyKnownVerses),
          ]));
      when(() => I<CurrentAccount>().inverseLimit).thenReturn(5);

      // Tap inverse button many times and collect which verse IDs appear.
      // With random sampling, we expect to eventually see verses beyond the
      // first 5 (ids 105-109). With the bug, only ids 100-104 ever appear.
      final allSeenIds = <int>{};
      for (int run = 0; run < 20; run++) {
        await tester.pumpWidget(_boilerplate(const BoxFabRow()));
        await tester.tap(find.byKey(const Key('inverseBtn')));
        final captured =
            verify(() => flashcardBloc.add(captureAny())).captured.last;
        final loaded = captured as FlashcardLoaded;
        expect(loaded.verses, hasLength(5));
        allSeenIds.addAll(loaded.verses.map((v) => v.id));
        reset(flashcardBloc);
        when(() => flashcardBloc.stream).thenAnswer((_) => NeverStream());
        reset(nav);
        when(() => nav.stream).thenAnswer((_) => NeverStream());
      }

      // With true random sampling over 20 runs, the probability of never
      // seeing any of ids 105-109 is astronomically low (~(1/2)^20 per id).
      expect(allSeenIds, containsAll([105, 106, 107, 108, 109]),
          reason: 'Inverse review should randomly sample from ALL known verses, '
              'not always pick the first inverseLimit verses');
    });

    testWidgets(
        'Launches inverse flashcards with single selected verse starts from it',
        (tester) async {
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => selectionBloc.state)
          .thenReturn(SelectionState({6: _knownVerses[1]}));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('inverseBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      final captured =
          verify(() => flashcardBloc.add(captureAny())).captured.first;
      expect(captured, isA<FlashcardLoaded>());
      final loaded = captured as FlashcardLoaded;
      expect(loaded.verses, hasLength(2));
      expect(loaded.index, equals(0));
      expect(loaded.verses[0].id, equals(6));
      verify(() => nav.go(HomeFlashcardPath(id: 6), propagates: false))
          .called(1);
    });

    testWidgets(
        'Inverse single-selection samples from all verses, not a positional window',
        (tester) async {
      final manyKnownVerses = List.generate(
          10, (i) => Verse('k$i', 'p$i', id: 100 + i, modified: 0, accountId: 1));
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => versesKnownBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.LEVEL_ASC, manyKnownVerses));
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, manyKnownVerses),
          ]));
      when(() => I<CurrentAccount>().inverseLimit).thenReturn(5);

      // Select the first verse (id 100) — with batchWindow bug, only
      // ids 100-104 would ever appear. With random sampling, later ids appear too.
      final selectedVerse = manyKnownVerses[0];
      when(() => selectionBloc.state)
          .thenReturn(SelectionState({selectedVerse.id: selectedVerse}));

      final allSeenIds = <int>{};
      for (int run = 0; run < 20; run++) {
        await tester.pumpWidget(_boilerplate(const BoxFabRow()));
        await tester.tap(find.byKey(const Key('inverseBtn')));
        final captured =
            verify(() => flashcardBloc.add(captureAny())).captured.last;
        final loaded = captured as FlashcardLoaded;
        expect(loaded.verses, hasLength(5));
        expect(loaded.verses[0].id, equals(100),
            reason: 'Selected verse must always be first');
        allSeenIds.addAll(loaded.verses.map((v) => v.id));
        reset(flashcardBloc);
        when(() => flashcardBloc.stream).thenAnswer((_) => NeverStream());
        reset(nav);
        when(() => nav.stream).thenAnswer((_) => NeverStream());
      }

      expect(allSeenIds, containsAll([105, 106, 107, 108, 109]),
          reason: 'Single-selection inverse should randomly sample from ALL '
              'known verses, not just a positional window');
    });
  });

  group('BoxFab visibility', () {
    setUp(() {
      when(() => versesNewBloc.stream).thenAnswer((_) => NeverStream());
      when(() => versesDueBloc.stream).thenAnswer((_) => NeverStream());
      when(() => versesKnownBloc.stream).thenAnswer((_) => NeverStream());
      when(() => versesAllBloc.stream).thenAnswer((_) => NeverStream());
    });

    testWidgets('Hides action buttons when NEW is empty', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.NEW));
      when(() => versesNewBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.CANON_ASC, []));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabAddFinder = find.byType(BoxFabAdd);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabAddFinder, findsOneWidget);
      expect(fabPlayFinder, findsNothing);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Displays action buttons when NEW has verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.NEW));
      when(() => versesNewBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.CANON_ASC, _newVerses));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabAddFinder = find.byType(BoxFabAdd);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabAddFinder, findsOneWidget);
      expect(fabPlayFinder, findsOneWidget);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Hides action buttons when DUE is empty', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      when(() => versesDueBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.CANON_ASC, []));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabReviewFinder = find.byType(BoxFabReview);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabReviewFinder, findsNothing);
      expect(fabPlayFinder, findsNothing);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Displays action buttons when DUE has verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      when(() => versesDueBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.CANON_ASC, _dueVerses));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabReviewFinder = find.byType(BoxFabReview);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabReviewFinder, findsOneWidget);
      expect(fabPlayFinder, findsOneWidget);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Hides action buttons when KNOWN is empty', (tester) async {
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => versesKnownBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.CANON_ASC, []));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabInverseFinder = find.byType(BoxFabInverse);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabInverseFinder, findsNothing);
      expect(fabPlayFinder, findsNothing);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Displays action buttons when KNOWN has verses',
        (tester) async {
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => versesKnownBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.CANON_ASC, _knownVerses));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabInverseFinder = find.byType(BoxFabInverse);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabInverseFinder, findsOneWidget);
      expect(fabPlayFinder, findsOneWidget);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Hides action buttons when ALL is empty', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.ALL));
      when(() => versesAllBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.CANON_ASC, []));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabAddFinder = find.byType(BoxFabAdd);
      final fabReviewFinder = find.byType(BoxFabReview);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabAddFinder, findsOneWidget);
      expect(fabReviewFinder, findsNothing);
      expect(fabPlayFinder, findsNothing);
      expect(fabHelpFinder, findsOneWidget);
    });

    testWidgets('Displays action buttons when ALL has verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.ALL));
      when(() => versesAllBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.CANON_ASC, _allVerses));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabAddFinder = find.byType(BoxFabAdd);
      final fabReviewFinder = find.byType(BoxFabReview);
      final fabPlayFinder = find.byType(BoxFabTts);
      final fabHelpFinder = find.byType(HelpButton);
      expect(fabAddFinder, findsOneWidget);
      expect(fabReviewFinder, findsOneWidget);
      expect(fabPlayFinder, findsOneWidget);
      expect(fabHelpFinder, findsOneWidget);
    });
  });

  group('FabTts', () {
    late TtsHandler ttsHandler;

    setUp(() {
      if (I.isRegistered<TtsHandler>()) I.unregister<TtsHandler>();
      ttsHandler = MockTtsHandler();
      when(() => ttsHandler.play()).thenAnswer(((_) async {}));
      I.registerSingleton<TtsHandler>(ttsHandler);
      when(() => versesAllBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.RANDOM, _allVerses));
      when(() => versesAllBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET_ASC, _allVerses),
          ]));
    });

    testWidgets('Starts playback with first verse of box', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.ALL));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('ttsBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => ttsHandler.setUp(_allVerses, index: 0, box: VerseBox.ALL))
          .called(1);
      verify(() => ttsHandler.play()).called(1);
    });

    testWidgets('Starts playback with first selected verse', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.ALL));
      when(() => selectionBloc.state)
          .thenReturn(SelectionState({4: _allVerses[1]}));
      when(() => selectionBloc.stream).thenAnswer((_) => Stream.fromIterable([
            SelectionState({1: _allVerses[1]})
          ]));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('ttsBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => ttsHandler.setUp(_allVerses, index: 1, box: VerseBox.ALL))
          .called(1);
      verify(() => ttsHandler.play()).called(1);
    });

    testWidgets('Starts playback from topmost selected verse in display order',
        (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.ALL));
      // Select verse at index 3 first, then verse at index 0 — map insertion
      // order is [6, 3], but display order should pick index 0 (id 3).
      when(() => selectionBloc.state).thenReturn(
          SelectionState({6: _allVerses[3], 3: _allVerses[0]}));
      when(() => selectionBloc.stream).thenAnswer((_) => NeverStream());
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('ttsBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => ttsHandler.setUp(_allVerses, index: 0, box: VerseBox.ALL))
          .called(1);
      verify(() => ttsHandler.play()).called(1);
    });
  });
}

List<Verse> _newVerses = [
  Verse('new1', 'p1', id: 1, modified: 0, accountId: 1),
];
List<Verse> _dueVerses = [
  Verse('due3', 'p3', id: 3, modified: 0, accountId: 1),
  Verse('due4', 'p4', id: 4, modified: 0, accountId: 1),
];
List<Verse> _knownVerses = [
  Verse('known5', 'p5', id: 5, modified: 0, accountId: 1),
  Verse('known6', 'p6', id: 6, modified: 0, accountId: 1),
];
List<Verse> _allVerses = _dueVerses + _knownVerses;

Widget _boilerplate(Widget child) => MultiBlocProvider(providers: [
      BlocProvider<TabBloc>.value(value: I<TabBloc>()),
      BlocProvider<FlashcardBloc>.value(value: I<FlashcardBloc>()),
      BlocProvider<SelectionBloc>.value(value: I<SelectionBloc>()),
      BlocProvider<NavigationCubit>.value(value: I<NavigationCubit>()),
      BlocProvider<ScoresBloc>.value(value: I<ScoresBloc>()),
    ], child: MaterialApp(home: Scaffold(body: child)));
