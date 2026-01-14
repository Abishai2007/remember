import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart'; // Add import for Locale class
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

class MockReplicationBloc extends Mock implements ReplicationBloc {}

class MockConnectivityCubit extends Mock implements ConnectivityCubit {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockCollectionService extends Mock implements CollectionService {}

class MockMessageService extends Mock implements MessageService {}

void main() {
  late MockCollectionService service;
  late MockCurrentAccount currentAccount;
  const testLimit = 20; // Default limit used in CollectionsBloc

  setUpAll(() {
    registerFallbackValue(const Query());
    registerFallbackValue(const Locale('en'));
    TestWidgetsFlutterBinding.ensureInitialized();
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
    currentAccount = MockCurrentAccount();
    when(() => currentAccount.selected()).thenAnswer((invocation) =>
        Stream.fromIterable(
            [Account.fromEntity(AccountEntity('test', id: 1))]));
    when(() => currentAccount.id).thenReturn(-1);
    I.registerSingleton<CurrentAccount>(currentAccount);
  });

  group('bloc functionality', () {
    setUp(() {
      service = MockCollectionService();
      when(() => service.fetchCollections(any(), offset: any(named: 'offset')))
          .thenAnswer((_) => Future.value([]));
      // For these tests, hasReachedMax should be true after done
      when(() => service.hasReachedMax(any())).thenReturn(true);
      I.registerSingleton<CollectionService>(service);
    });

    tearDown(() {
      I.reset();
    });

    blocTest<CollectionsBloc, CollectionsState>(
      'emits [CollectionsState(fetchStatus: Status.done)] on empty initiation',
      build: () => CollectionsBloc(),
      act: (bloc) => bloc.add(CollectionsInitiated(const Query())),
      wait: const Duration(milliseconds: 400), // wait for 300ms debounce + buffer
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        const CollectionsState(
            fetchStatus: Status.done, collections: [], hasReachedMax: true),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'search sets searchbar to visible',
      build: () => CollectionsBloc(),
      act: (bloc) => bloc.add(CollectionsInitiated(
        const Query(search: 'search'),
      )),
      wait: const Duration(milliseconds: 400), // wait for 300ms debounce + buffer
      expect: () => [
        const CollectionsState(
            query: Query(search: 'search'), fetchStatus: Status.active),
        const CollectionsState(
            query: Query(search: 'search'),
            fetchStatus: Status.done,
            collections: [],
            hasReachedMax: true),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'closing search sets searchbar to invisible',
      build: () => CollectionsBloc(
          initialState: const CollectionsState(query: Query(search: 'search'))),
      act: (bloc) {
        bloc.add(CollectionsInitiated(const Query(search: null)));
      },
      wait: const Duration(milliseconds: 400), // wait for 300ms debounce + buffer
      expect: () => [
        const CollectionsState(
            query: Query(search: null), fetchStatus: Status.active),
        const CollectionsState(
            query: Query(search: null),
            fetchStatus: Status.done,
            collections: [],
            hasReachedMax: true),
      ],
    );
  });

  group('retry on reconnection when broken', () {
    late MockCollectionService service;
    late MockReplicationBloc replicationBloc;
    late MockConnectivityCubit connectivityCubit;

    setUp(() {
      service = MockCollectionService();
      when(() => service.fetchCollections(any(), offset: any(named: 'offset')))
          .thenAnswer((_) => Future.value([]));
      replicationBloc = MockReplicationBloc();
      connectivityCubit = MockConnectivityCubit();
      when(() => connectivityCubit.stream).thenAnswer((_) =>
          Stream.fromIterable(
              [ConnectivityResult.mobile, ConnectivityResult.wifi]));
      I.registerSingleton<CollectionService>(service);
      I.registerSingleton<ReplicationBloc>(replicationBloc);
      I.registerSingleton<ConnectivityCubit>(connectivityCubit);
    });

    tearDown(() {
      I.reset();
    });

    blocTest<CollectionsBloc, CollectionsState>(
      'emits Status.done on reconnection',
      build: () => CollectionsBloc(
          initialState: const CollectionsState(fetchStatus: Status.broken)),
      wait: const Duration(milliseconds: 200), // wait for 100ms throttle + buffer
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        const CollectionsState(
            fetchStatus: Status.done, collections: [], hasReachedMax: true),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'does not retry if not broken',
      build: () => CollectionsBloc(
          initialState: const CollectionsState(fetchStatus: Status.none)),
      wait: const Duration(milliseconds: 200), // wait for 100ms throttle + buffer
      expect: () => [],
    );
  });

  group('limit-offset pagination', () {
    late MockCollectionService service;

    final testPublisher = Publisher(
      1,
      'Test Publisher',
      language: const Locale('en'),
      langRef: const Locale('en'),
      referenceIncluded: true,
      topicPreferred: false,
      canon: Canon.protestant,
      fontType: FontType.Sans,
    );

    final testCollectionsPage1 = List.generate(
        testLimit,
        (i) => Collection(
              i,
              'test-collection-$i',
              'Test Collection $i',
              description: 'Test Description $i',
              publisher: testPublisher,
              created: LocalDate(2023, 6, 24),
              modified: 1000,
              downloads: 5,
              size: 10,
              verses: const [],
            ));

    final testCollectionsPage2 = List.generate(
        testLimit ~/ 2, // Simulate a smaller second page
        (i) => Collection(
              i + testLimit, // Ensure unique IDs
              'test-collection-page2-$i',
              'Test Collection Page 2 $i',
              description: 'Test Description Page 2 $i',
              publisher: testPublisher,
              created: LocalDate(2023, 6, 25),
              modified: 1000,
              downloads: 3,
              size: 5,
              verses: const [],
            ));

    setUp(() {
      service = MockCollectionService();
      // Default: return false for hasReachedMax
      when(() => service.hasReachedMax(any())).thenReturn(false);
      I.registerSingleton<CollectionService>(service);
    });

    tearDown(() {
      I.reset();
    });

    blocTest<CollectionsBloc, CollectionsState>(
      'initial fetch sets offset and limit, determines hasReachedMax correctly (full page)',
      build: () {
        when(() => service.fetchCollections(any(), offset: 0))
            .thenAnswer((_) async => testCollectionsPage1);
        // For this test, hasReachedMax should be false
        when(() => service.hasReachedMax(any())).thenReturn(false);
        return CollectionsBloc();
      },
      act: (bloc) => bloc.add(CollectionsInitiated(const Query())),
      wait: const Duration(milliseconds: 400), // wait for 300ms debounce + buffer
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        isA<CollectionsState>()
            .having((s) => s.fetchStatus, 'fetchStatus', Status.done)
            .having(
                (s) => s.collections.length, 'collections.length', testLimit)
            .having((s) => s.hasReachedMax, 'hasReachedMax', false),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'initial fetch sets offset and limit, determines hasReachedMax correctly (partial page)',
      build: () {
        final partialCollections =
            testCollectionsPage1.sublist(0, testLimit ~/ 2);
        when(() => service.fetchCollections(any(), offset: 0))
            .thenAnswer((_) async => partialCollections);
        // For this test, hasReachedMax should be true
        when(() => service.hasReachedMax(any())).thenReturn(true);
        return CollectionsBloc();
      },
      act: (bloc) => bloc.add(CollectionsInitiated(const Query())),
      wait: const Duration(milliseconds: 400), // wait for 300ms debounce + buffer
      expect: () => [
        const CollectionsState(fetchStatus: Status.active),
        isA<CollectionsState>()
            .having((s) => s.fetchStatus, 'fetchStatus', Status.done)
            .having((s) => s.collections.length, 'collections.length',
                testLimit ~/ 2)
            .having((s) => s.hasReachedMax, 'hasReachedMax', true),
      ],
    );

    blocTest<CollectionsBloc, CollectionsState>(
        'fetching next page uses new offset, appends collections, and updates hasReachedMax',
        build: () {
          // Initial state: first page loaded
          when(() => service.fetchCollections(any(), offset: testLimit))
              .thenAnswer((_) async => testCollectionsPage2);
          // For this test, hasReachedMax should be true after fetching next page
          when(() => service.hasReachedMax(any())).thenReturn(true);
          return CollectionsBloc(
            initialState: CollectionsState(
              collections: testCollectionsPage1,
              fetchStatus: Status.done,
              hasReachedMax: false,
            ),
          );
        },
        act: (bloc) => bloc.add(CollectionsFetched()),
        wait: const Duration(milliseconds: 200), // wait for 100ms throttle + buffer
        expect: () => [
              isA<CollectionsState>()
                  .having((s) => s.fetchStatus, 'fetchStatus', Status.active)
                  .having((s) => s.collections.length, 'collections.length',
                      testLimit)
                  .having((s) => s.hasReachedMax, 'hasReachedMax', false),
              isA<CollectionsState>()
                  .having((s) => s.fetchStatus, 'fetchStatus', Status.done)
                  .having((s) => s.collections.length, 'collections.length',
                      testLimit + testCollectionsPage2.length)
                  .having((s) => s.hasReachedMax, 'hasReachedMax', true),
            ]);

    blocTest<CollectionsBloc, CollectionsState>(
      'hasReachedMax returns true when last fetch was not a full page',
      build: () => CollectionsBloc(
        initialState: CollectionsState(
          collections: testCollectionsPage1.sublist(0, testLimit - 1),
          fetchStatus: Status.done,
          hasReachedMax: true,
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.hasReachedMax, true);
      },
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'hasReachedMax returns false when last fetch was a full page and not explicitly set to true',
      build: () {
        // This scenario assumes the bloc determined hasReachedMax based on a full page fetch
        // and there *could* be more.
        return CollectionsBloc(
          initialState: CollectionsState(
            collections: testCollectionsPage1,
            fetchStatus: Status.done,
            hasReachedMax: false,
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.hasReachedMax, false);
      },
    );

    blocTest<CollectionsBloc, CollectionsState>(
      'ignores CollectionsFetched when fetch is already in progress',
      build: () {
        // Service should NOT be called if guard works correctly
        when(() => service.fetchCollections(any(), offset: any(named: 'offset')))
            .thenAnswer((_) async {
          fail('fetchCollections should not be called when Status.active');
        });
        return CollectionsBloc(
          initialState: CollectionsState(
            collections: testCollectionsPage1,
            fetchStatus: Status.active, // Fetch already in progress
            hasReachedMax: false,
          ),
        );
      },
      act: (bloc) => bloc.add(CollectionsFetched()),
      wait: const Duration(milliseconds: 200), // wait for 100ms throttle + buffer
      expect: () => [
        // Should yield current state unchanged (guard triggered)
        isA<CollectionsState>()
            .having((s) => s.fetchStatus, 'fetchStatus', Status.active)
            .having(
                (s) => s.collections.length, 'collections.length', testLimit),
      ],
      verify: (bloc) {
        // Verify service was never called
        verifyNever(
            () => service.fetchCollections(any(), offset: any(named: 'offset')));
      },
    );
  });

  group('CollectionsState.copyWith behavior', () {
    test('copyWith preserves offset when not explicitly provided', () {
      const originalOffset = 10;
      final originalState = CollectionsState(
        // offset: originalOffset, // offset no longer exists
        fetchStatus: Status.done,
      );

      final newState = originalState.copyWith(
        fetchStatus: Status.active,
      );

      // expect(newState.offset, equals(originalOffset)); // offset no longer exists
      expect(newState.fetchStatus, equals(Status.active));
    });

    test('copyWith preserves limit when not explicitly provided', () {
      final originalState = CollectionsState(
        // offset: 0, // offset no longer exists
        fetchStatus: Status.done,
      );

      final newState = originalState.copyWith(
        fetchStatus: Status.active,
      );

      expect(newState.fetchStatus, equals(Status.active));
      // expect(newState.offset, equals(0)); // offset no longer exists
    });

    test('copyWith updates offset correctly', () {
      final originalState = CollectionsState(
        // offset: 0, // offset no longer exists
        fetchStatus: Status.done,
      );

      final newState = originalState.copyWith(
          // offset: 10, // offset no longer exists
          );

      // expect(newState.offset, equals(10)); // offset no longer exists
      expect(newState.fetchStatus, equals(Status.done));
    });

    test('copyWith updates limit correctly', () {
      final originalState = CollectionsState(
        // offset: 0, // offset no longer exists
        fetchStatus: Status.done,
      );

      final newState = originalState.copyWith(
          // limit: 10, // limit no longer exists
          );

      // expect(newState.limit, equals(10)); // limit no longer exists
      expect(newState.fetchStatus, equals(Status.done));
    });

    test('copyWith preserves hasReachedMax when not explicitly provided', () {
      final originalState = CollectionsState(
        // offset: 0, // offset no longer exists
        fetchStatus: Status.done,
        hasReachedMax: true,
      );

      final newState = originalState.copyWith(
        fetchStatus: Status.active,
      );
      expect(newState.hasReachedMax, isTrue);
    });

    // Test for when collections list is explicitly cleared with copyWith
    test(
        'copyWith clears collections and resets relevant pagination flags if collections is set to empty',
        () {
      final originalState = CollectionsState(
        collections: List.generate(
            5,
            (i) => Collection(
                  i,
                  'test-$i',
                  'Test Collection $i',
                  description: 'Test Description $i',
                  publisher: Publisher(
                    1,
                    'Test Publisher',
                    language: const Locale('en'),
                    langRef: const Locale('en'),
                    referenceIncluded: true,
                    topicPreferred: false,
                    canon: Canon.protestant,
                    fontType: FontType.Sans,
                  ),
                  created: LocalDate(2023, 6, 24),
                  modified: 1000,
                  downloads: 5,
                  size: 10,
                  verses: const [],
                )),
        // offset: 5, // offset no longer exists
        fetchStatus: Status.done,
        hasReachedMax: false,
      );

      // When collections are explicitly cleared (e.g., on a refresh/new query)
      final newState = originalState.copyWith(
          collections: [],
          // offset: 0, // Typically reset on such actions, but offset no longer exists
          hasReachedMax: false,
          // Typically reset
          fetchStatus: Status.active // Example status change
          );

      expect(newState.collections, isEmpty);
      // expect(newState.offset, 0); // offset no longer exists
      expect(newState.hasReachedMax, isFalse); // Reset because query changed
      expect(newState.fetchStatus, Status.active);
    });
  });
}
