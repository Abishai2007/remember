import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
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
    late final List<Verse> testVerses;
    late HomeFlashcardBloc flashcardBloc;
    late MockNavigationCubit nav;

    setUpAll(() {
      registerFallbackValue(AppRoutePathFake());
      di.registerFactory<UndoBloc>(() => MockUndoBloc());
      di.registerFactory<VersesBloc>(() => MockVersesBloc());
      di.registerFactory<ScoresBloc>(() => MockScoresBloc());
      di.registerFactory<EntitiesRepository<VerseEntity>>(
          () => MockVersesRepository());
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      di.registerFactory<Settings>(() => settings);
      di.registerFactory<CurrentAccount>(() => CurrentAccount());
      final tabBloc = MockTabBloc();
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      di.registerFactory<TabBloc>(() => tabBloc);
      testVerses = [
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
          tags: {1: 'tag1'},
        ),
        Verse(
          'ref2',
          'pas2',
          id: 2,
          modified: 0,
          accountId: 1,
          tags: {2: 'tag2'},
        ),
      ];
      final versesNewBloc = MockOrderedVersesNewBloc();
      when(() => versesNewBloc.state).thenReturn(OrderInProgress());
      when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
      di.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
      final versesDueBloc = MockOrderedVersesDueBloc();
      when(() => versesDueBloc.state).thenReturn(OrderInProgress());
      when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET, testVerses),
          ]));
      di.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
      final versesKnownBloc = MockOrderedVersesKnownBloc();
      when(() => versesKnownBloc.state).thenReturn(OrderInProgress());
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
      di.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    });

    setUp(() {
      // rebuild objects that are modified by tests
      if (di.isRegistered<NavigationCubit>()) di.unregister<NavigationCubit>();
      nav = MockNavigationCubit();
      when(() => nav.stream).thenAnswer((_) => NeverStream());
      when(() => nav.appStateStream).thenAnswer((_) => NeverStream());
      di.registerSingleton<NavigationCubit>(nav);
    });

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'updates navigation when flashcards are cancelled',
        build: () => HomeFlashcardBloc(),
        act: (bloc) {
          bloc.add(FlashcardLoaded(
              verses: testVerses, box: VerseBox.DUE, index: 0, inverse: false));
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
          when(() => nav.appStateStream).thenAnswer((_) =>
              Stream.fromIterable([HomeFlashcardPath(VerseBox.KNOWN, id: 3)]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () => HomeFlashcardBloc(),
        expect: () => [
              isA<FlashcardRun>(),
            ],
        verify: (bloc) => verify(() => nav.updateHomeFlashcard(box: VerseBox.DUE)).called(1));

    blocTest<HomeFlashcardBloc, FlashcardState>(
        'emits [FlashcardRun()] and updates navigation when review session is started by navigation event',
        setUp: () {
          if (di.isRegistered<NavigationCubit>()) {
            di.unregister<NavigationCubit>();
          }
          nav = MockNavigationCubit();
          when(() => nav.stream).thenAnswer((_) => NeverStream());
          when(() => nav.appStateStream).thenAnswer((_) =>
              Stream.fromIterable([HomeFlashcardPath(VerseBox.KNOWN, id: 3)]));
          di.registerSingleton<NavigationCubit>(nav);
        },
        build: () => HomeFlashcardBloc(),
        expect: () => [
              isA<FlashcardRun>(),
            ],
        verify: (bloc) => verify(() => nav.updateHomeFlashcard(box: VerseBox.DUE)).called(1));
  });
}
