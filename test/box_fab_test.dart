import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockTabBloc extends Mock implements TabBloc {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}

class MockFlashcardBloc extends Mock implements FlashcardBloc {}

class MockSelectionBloc extends Mock implements SelectionBloc {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockL10n extends Mock implements L10n {}

class MockSettings extends Mock implements Settings {}

class MockBox extends Mock implements Box<String> {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

void main() {
  late MockSettings settings;
  late TabBloc tabBloc;
  late NavigationCubit nav;
  late FlashcardBloc flashcardBloc;
  late SelectionBloc selectionBloc;

  setUp(() {
    if (di.isRegistered<Settings>()) di.unregister<Settings>();
    settings = MockSettings();
    when(() => settings.deviceId).thenReturn(1);
    di.registerSingleton<Settings>(settings);

    if (di.isRegistered<CurrentAccount>()) di.unregister<CurrentAccount>();
    final currentAccount = MockCurrentAccount();
    when(() => currentAccount.id).thenReturn(1);
    di.registerSingleton<CurrentAccount>(currentAccount);

    if (di.isRegistered<TabBloc>()) di.unregister<TabBloc>();
    tabBloc = MockTabBloc();
    when(() => tabBloc.stream).thenAnswer((_) => NeverStream());
    when(() => tabBloc.propagateStream).thenAnswer((_) => NeverStream());
    di.registerSingleton<TabBloc>(tabBloc);

    if (di.isRegistered<FlashcardBloc>()) di.unregister<FlashcardBloc>();
    flashcardBloc = MockFlashcardBloc();
    when(() => flashcardBloc.stream).thenAnswer((_) => NeverStream());
    di.registerSingleton<FlashcardBloc>(flashcardBloc);

    if (di.isRegistered<SelectionBloc>()) di.unregister<SelectionBloc>();
    selectionBloc = MockSelectionBloc();
    when(() => selectionBloc.state).thenReturn(const SelectionState({}));
    when(() => selectionBloc.stream).thenAnswer((_) => NeverStream());
    di.registerSingleton<SelectionBloc>(selectionBloc);

    if (di.isRegistered<NavigationCubit>()) di.unregister<NavigationCubit>();
    nav = MockNavigationCubit();
    when(() => nav.stream).thenAnswer((_) => NeverStream());
    di.registerSingleton<NavigationCubit>(nav);

    if (di.isRegistered<OrderedVersesNewBloc>())
      di.unregister<OrderedVersesNewBloc>();
    if (di.isRegistered<OrderedVersesDueBloc>())
      di.unregister<OrderedVersesDueBloc>();
    if (di.isRegistered<OrderedVersesKnownBloc>())
      di.unregister<OrderedVersesKnownBloc>();
    if (di.isRegistered<OrderedVersesAllBloc>())
      di.unregister<OrderedVersesAllBloc>();
    final versesNewBloc = MockOrderedVersesNewBloc();
    final versesDueBloc = MockOrderedVersesDueBloc();
    final versesKnownBloc = MockOrderedVersesKnownBloc();
    final versesAllBloc = MockOrderedVersesAllBloc();
    di.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
    di.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
    di.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    di.registerSingleton<OrderedVersesAllBloc>(versesAllBloc);
    when(() => versesNewBloc.state)
        .thenReturn(const OrderSuccess(VerseOrder.CANON, []));
    when(() => versesNewBloc.box).thenReturn(VerseBox.NEW);
    when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
          const OrderSuccess(VerseOrder.ALPHABET, []),
        ]));
    when(() => versesDueBloc.state)
        .thenReturn(OrderSuccess(VerseOrder.DATE, _testVerses().sublist(0, 1)));
    when(() => versesDueBloc.box).thenReturn(VerseBox.DUE);
    when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET, _testVerses().sublist(0, 1)),
        ]));
    when(() => versesKnownBloc.state).thenReturn(
        OrderSuccess(VerseOrder.LEVEL, _testVerses().sublist(1, 3)));
    when(() => versesKnownBloc.box).thenReturn(VerseBox.KNOWN);
    when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET, _testVerses().sublist(1, 3)),
        ]));
    when(() => versesAllBloc.state)
        .thenReturn(OrderSuccess(VerseOrder.RANDOM, _testVerses()));
    when(() => versesAllBloc.box).thenReturn(VerseBox.ALL);
    when(() => versesAllBloc.stream).thenAnswer((_) => Stream.fromIterable([
          OrderSuccess(VerseOrder.ALPHABET, _testVerses()),
        ]));

    if (di.isRegistered<L10n>()) di.unregister<L10n>();
    final l10n = MockL10n();
    when(() => l10n.t8(any())).thenReturn('mocked translation');
    when(() => l10n.t8(any(), any())).thenReturn('mocked translation');
    di.registerSingleton<L10n>(l10n);
    registerFallbackValue(const FlashcardInitiated(0));
  });

  group('BoxFab', () {
    setUp(() {
      // group specific set up
    });

    testWidgets('Navigates to verse editor when pressed', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.NEW));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('addBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => nav.go(HomePath(VerseBox.NEW, activity: HomeActivity.add)))
          .called(1);
    });

    testWidgets('Launches flashcards with all verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('reviewBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      verify(() => flashcardBloc.add(FlashcardLoaded(
          verses: _testVerses(),
          box: VerseBox.DUE,
          inverse: false))).called(greaterThan(0));
      verify(() =>
              nav.go(HomeFlashcardPath(VerseBox.DUE, id: 3), propagates: false))
          .called(1);
    });

    testWidgets('Launches flashcards with selected verses', (tester) async {
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      when(() => selectionBloc.state)
          .thenReturn(SelectionState({1: _testVerses()[1]}));
      await tester.pumpWidget(_boilerplate(const BoxFabRow()));
      final fabFinder = find.byKey(const Key('reviewBtn'));
      expect(fabFinder, findsOneWidget);
      await tester.tap(fabFinder);
      final captured =
          verify(() => flashcardBloc.add(captureAny())).captured.first;
      expect(captured, isA<FlashcardLoaded>());
      final verses = (captured as FlashcardLoaded).verses;
      expect(verses, hasLength(1));
      expect(verses[0].id, equals(1));
      verify(() =>
              nav.go(HomeFlashcardPath(VerseBox.DUE, id: 1), propagates: false))
          .called(1);
    });
  });
}

List<Verse> _testVerses() => [
      Verse(
        'ref3',
        'pas3',
        id: 3,
        modified: 0,
        accountId: 1,
      ),
      Verse(
        'ref1',
        'pas1',
        id: 1,
        modified: 0,
        accountId: 1,
        tags: const {1: 'tag1'},
      ),
      Verse(
        'ref2',
        'pas2',
        id: 2,
        modified: 0,
        accountId: 1,
        tags: const {2: 'tag2'},
      ),
    ];

Widget _boilerplate(Widget child) => MultiBlocProvider(providers: [
      BlocProvider<TabBloc>.value(value: di<TabBloc>()),
      BlocProvider<FlashcardBloc>.value(value: di<FlashcardBloc>()),
      BlocProvider<SelectionBloc>.value(value: di<SelectionBloc>()),
      BlocProvider<NavigationCubit>.value(value: di<NavigationCubit>()),
    ], child: MaterialApp(home: Scaffold(body: child)));
