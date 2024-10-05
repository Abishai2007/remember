import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/app_route_path.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockVersesBloc extends Mock implements VersesBloc {}

class MockScoresBloc extends Mock implements ScoresBloc {}

class MockVersesRepository extends Mock
    implements EntitiesRepository<VerseEntity> {}

class MockSettings extends Mock implements Settings {}

class MockUndoBloc extends Mock implements UndoBloc {}

class MockTabBloc extends Mock implements TabBloc {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}

class AppRoutePathFake extends Fake implements AppRoutePath {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeFlashcardBloc', () {
    late MockNavigationCubit nav;

    setUpAll(() {
      final settings = MockSettings();
      final tabBloc = MockTabBloc();
      final versesNewBloc = MockOrderedVersesNewBloc();
      final versesDueBloc = MockOrderedVersesDueBloc();
      final versesKnownBloc = MockOrderedVersesKnownBloc();
      registerFallbackValue(AppRoutePathFake());
      di.registerSingleton<UndoBloc>(MockUndoBloc());
      di.registerSingleton<VersesBloc>(MockVersesBloc());
      di.registerSingleton<ScoresBloc>(MockScoresBloc());
      di.registerSingleton<EntitiesRepository<VerseEntity>>(
          MockVersesRepository());
      di.registerSingleton<Settings>(settings);
      di.registerSingleton<CurrentAccount>(CurrentAccount());
      di.registerSingleton<TabBloc>(tabBloc);
      di.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
      di.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
      di.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
      when(() => settings.deviceId).thenReturn(0);
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => versesNewBloc.state).thenReturn(OrderInProgress());
      when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
      when(() => versesDueBloc.state).thenReturn(OrderInProgress());
      when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET, _testVerses()),
          ]));
      when(() => versesKnownBloc.state).thenReturn(OrderInProgress());
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
    });

    setUp(() {
      // rebuild objects that are modified by tests
      if (di.isRegistered<NavigationCubit>()) di.unregister<NavigationCubit>();
      nav = MockNavigationCubit();
      when(() => nav.stream).thenAnswer((_) => NeverStream());
      when(() => nav.propagateStream).thenAnswer((_) => NeverStream());
      di.registerSingleton<NavigationCubit>(nav);
    });

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'updates navigation when flashcards are cancelled',
        build: () => HomeFlashcardBloc(),
        act: (bloc) {
          bloc.add(FlashcardLoaded(
              verses: _testVerses(),
              box: VerseBox.DUE,
              index: 0,
              inverse: false));
          bloc.add(FlashcardCancelled());
        },
        expect: () => [
              isA<FlashcardRun>(),
              isA<FlashcardLoadInProgress>(),
            ],
        verify: (bloc) => verify(() => nav.goHome()).called(1));

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'emits [FlashcardRun()] and updates navigation when review session is started by navigation event',
        setUp: () {
          if (di.isRegistered<NavigationCubit>()) {
            di.unregister<NavigationCubit>();
          }
          nav = MockNavigationCubit();
          when(() => nav.stream).thenAnswer((_) => NeverStream());
          when(() => nav.propagateStream).thenAnswer((_) =>
              Stream.fromIterable([HomeFlashcardPath(VerseBox.KNOWN, id: 3)]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () => HomeFlashcardBloc(),
        expect: () => [
              isA<FlashcardRun>(),
            ],
        verify: (bloc) =>
            verify(() => nav.updateHomeFlashcard(box: VerseBox.DUE)).called(1));

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'emits [FlashcardRun()] and updates navigation when review session is started by navigation event',
        setUp: () {
          if (di.isRegistered<NavigationCubit>()) {
            di.unregister<NavigationCubit>();
          }
          nav = MockNavigationCubit();
          when(() => nav.stream).thenAnswer((_) => NeverStream());
          when(() => nav.propagateStream).thenAnswer((_) =>
              Stream.fromIterable([HomeFlashcardPath(VerseBox.KNOWN, id: 3)]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () => HomeFlashcardBloc(),
        expect: () => [
              isA<FlashcardRun>(),
            ],
        verify: (bloc) =>
            verify(() => nav.updateHomeFlashcard(box: VerseBox.DUE)).called(1));

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'adds FlashcardCancelled on change from HomeFlashcardPath to HomePath',
        setUp: () {
          if (di.isRegistered<NavigationCubit>()) {
            di.unregister<NavigationCubit>();
          }
          nav = MockNavigationCubit();
          when(() => nav.stream).thenAnswer((_) => NeverStream());
          when(() => nav.propagateStream).thenAnswer((_) =>
              Stream.fromIterable([
                HomeFlashcardPath(VerseBox.KNOWN, id: 3),
                HomePath(VerseBox.KNOWN)
              ]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () =>
            HomeFlashcardBloc(const FlashcardRun(verses: [], inverse: false)),
        expect: () => [
              isA<FlashcardLoadInProgress>(),
              isA<FlashcardRun>(),
            ],
        verify: (bloc) => verify(() => nav.goHome()).called(1));

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'does not add FlashcardCancelled from any other state than HomeFlashcardPath to HomePath.',
        setUp: () {
          if (di.isRegistered<NavigationCubit>()) {
            di.unregister<NavigationCubit>();
          }
          nav = MockNavigationCubit();
          when(() => nav.stream).thenAnswer((_) => NeverStream());
          when(() => nav.propagateStream).thenAnswer((_) => Stream.fromIterable(
              [CollectionsPath(), HomePath(VerseBox.KNOWN)]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () =>
            HomeFlashcardBloc(const FlashcardRun(verses: [], inverse: false)),
        expect: () => [
              isA<FlashcardLoadInProgress>(),
            ],
        verify: (bloc) => verify(() => nav.goHome()).called(1));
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
