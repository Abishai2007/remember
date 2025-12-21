import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:repository/repository.dart';

class MockSubscriptionService extends Mock implements SubscriptionService {}
class MockTagsBloc extends Mock implements TagsBloc {}
class MockSettings extends Mock implements Settings {}
class MockReplicationBloc extends Mock implements ReplicationBloc {}

void main() {
  late MockSubscriptionService mockSubscriptionService;
  late MockTagsBloc mockTagsBloc;
  late MockSettings mockSettings;
  late MockReplicationBloc mockReplicationBloc;
  late StreamController<EntitiesState<TagEntity>> tagsStreamController;
  late StreamController<ReplicationState> replicationStreamController;

  setUp(() {
    mockSubscriptionService = MockSubscriptionService();
    mockTagsBloc = MockTagsBloc();
    mockSettings = MockSettings();
    mockReplicationBloc = MockReplicationBloc();
    tagsStreamController = StreamController<EntitiesState<TagEntity>>.broadcast();
    replicationStreamController = StreamController<ReplicationState>.broadcast();

    when(() => mockSettings.deviceId).thenReturn(1);
    // Mock TagsBloc stream to prevent subscription errors in BLoC constructor
    when(() => mockTagsBloc.stream).thenAnswer((_) => tagsStreamController.stream);
    // Mock ReplicationBloc stream for mobile tests
    when(() => mockReplicationBloc.stream).thenAnswer((_) => replicationStreamController.stream);

    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<SubscriptionService>(mockSubscriptionService);
    I.registerSingleton<TagsBloc>(mockTagsBloc);
    I.registerSingleton<ReplicationBloc>(mockReplicationBloc);
  });

  tearDown(() {
    tagsStreamController.close();
    replicationStreamController.close();
    I.reset();
  });

  group('SubscriptionUpdatesBloc - Core Functionality', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'emits [Checking, Available] when updates found',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100, // Makes it a subscription
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true}); // Has update

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'emits [Checking, None] when no updates',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: false}); // No update

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: false}, 0),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'emits None when no subscriptions exist',
      build: () {
        final regularTag = TagEntity(
          'Regular Tag',
          id: 1,
          modified: 1000,
          accountId: 1,
          // No originId - not a subscription
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([regularTag]),
        );

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesNone(),
      ],
      verify: (_) {
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'emits Error state when service throws exception',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenThrow(Exception('Network error'));

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        isA<SubscriptionUpdatesError>()
            .having((s) => s.message, 'message', contains('Network error')),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'filters out deleted tags before checking',
      build: () {
        final deletedSubscription = TagEntity(
          'Deleted Subscription',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
          deleted: true, // Deleted
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([deletedSubscription]),
        );

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesNone(),
      ],
      verify: (_) {
        // Should not call service with deleted tags
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'filters out non-subscription tags (no originId)',
      build: () {
        final tags = [
          TagEntity('Regular Tag', id: 1, modified: 1000, accountId: 1),
          TagEntity('Another Tag', id: 2, modified: 1000, accountId: 1),
        ];

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>(tags),
        );

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesNone(),
      ],
      verify: (_) {
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'correctly counts totalUpdates from flags map',
      build: () {
        final tags = [
          TagEntity('Sub 1', id: 1, modified: 1000, accountId: 1, originId: 100),
          TagEntity('Sub 2', id: 2, modified: 1000, accountId: 1, originId: 101),
          TagEntity('Sub 3', id: 3, modified: 1000, accountId: 1, originId: 102),
        ];

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>(tags),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {
                  1: true, // Has update
                  2: false, // No update
                  3: true, // Has update
                });

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true, 2: false, 3: true}, 2),
      ],
    );
  });

  group('SubscriptionUpdatesBloc - Debouncing', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'skips check within cooldown period',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck()); // First check
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const SubscriptionUpdatesCheck()); // Second check (too soon)
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        // No second Checking/Available because of cooldown
      ],
      verify: (_) {
        // Service should only be called once
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'clears cooldown on SubscriptionUpdatesCleared event',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck()); // First check
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const SubscriptionUpdatesCleared()); // Clear cooldown
        bloc.add(const SubscriptionUpdatesCheck()); // Second check (should work)
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        const SubscriptionUpdatesInitial(), // From cleared
        const SubscriptionUpdatesChecking(), // Second check works
        const SubscriptionUpdatesAvailable({1: true}, 1),
      ],
      verify: (_) {
        // Service should be called twice (before and after clear)
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(2);
      },
    );
  });

  group('SubscriptionUpdatesBloc - Edge Cases', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'handles empty flags map from service',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {}); // Empty map

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesNone(),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'handles null return from PlatformChannelGuard timeout',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        // Note: PlatformChannelGuard returns fallbackValue (empty map) on timeout
        // This is tested by returning empty map from service
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {}); // Simulates timeout fallback

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesNone(),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'handles mix of subscribed and regular tags',
      build: () {
        final tags = [
          TagEntity('Regular Tag', id: 1, modified: 1000, accountId: 1),
          TagEntity('Subscription', id: 2, modified: 1000, accountId: 1, originId: 100),
          TagEntity('Another Regular', id: 3, modified: 1000, accountId: 1),
          TagEntity('Another Subscription', id: 4, modified: 1000, accountId: 1, originId: 101),
        ];

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>(tags),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((invocation) async {
          // Verify only subscriptions are passed
          final passedTags = invocation.positionalArguments[0] as List<TagEntity>;
          expect(passedTags.length, 2);
          expect(passedTags.every((t) => t.isFromSubscription), true);
          return {2: true, 4: false};
        });

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) => bloc.add(const SubscriptionUpdatesCheck()),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({2: true, 4: false}, 1),
      ],
    );
  });

  group('SubscriptionUpdatesBloc - State Management', () {
    test('initial state is SubscriptionUpdatesInitial', () {
      final bloc = SubscriptionUpdatesBloc();
      expect(bloc.state, const SubscriptionUpdatesInitial());
      bloc.close();
    });

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'SubscriptionUpdatesCleared resets to initial state',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck());
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const SubscriptionUpdatesCleared());
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        const SubscriptionUpdatesInitial(),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'SubscriptionUpdatesClearedForTag clears flag for specific tag only',
      build: () {
        final subscriptionTags = [
          TagEntity('Subscription 1', id: 1, modified: 1000, accountId: 1, originId: 100),
          TagEntity('Subscription 2', id: 2, modified: 1000, accountId: 1, originId: 101),
          TagEntity('Subscription 3', id: 3, modified: 1000, accountId: 1, originId: 102),
        ];

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>(subscriptionTags),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true, 2: true, 3: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck());
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const SubscriptionUpdatesClearedForTag(2)); // Clear only tag 2
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true, 2: true, 3: true}, 3),
        const SubscriptionUpdatesAvailable({1: true, 2: false, 3: true}, 2),
      ],
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'SubscriptionUpdatesClearedForTag transitions to None when clearing last update',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck());
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const SubscriptionUpdatesClearedForTag(1)); // Clear the only tag
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        const SubscriptionUpdatesNone(),
      ],
    );
  });

  group('SubscriptionUpdatesBloc - Auto-Trigger Distinct Behavior', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'does not trigger multiple checks when TagsBloc emits multiple EntitiesLoadSuccess',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        // Setup mock to return success state
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // Simulate multiple tag updates that emit EntitiesLoadSuccess
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscription', id: 1, modified: 1000, accountId: 1, originId: 100),
        ]));
        await Future.delayed(const Duration(milliseconds: 50));
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscription', id: 1, modified: 2000, accountId: 1, originId: 100),
        ]));
        await Future.delayed(const Duration(milliseconds: 50));
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscription', id: 1, modified: 3000, accountId: 1, originId: 100),
        ]));
        await Future.delayed(const Duration(milliseconds: 100));
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        // No additional states even though TagsBloc emitted multiple times
      ],
      verify: (_) {
        // Service should only be called once despite multiple EntitiesLoadSuccess emissions
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'triggers check only once even after LoadInProgress -> LoadSuccess cycle',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        // Start with loading state
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadInProgress<TagEntity>(),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // First success - should trigger
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([
            TagEntity('Subscription', id: 1, modified: 1000, accountId: 1, originId: 100),
          ]),
        );
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscription', id: 1, modified: 1000, accountId: 1, originId: 100),
        ]));
        await Future.delayed(const Duration(milliseconds: 100));

        // Cycle back to LoadInProgress (e.g., refresh)
        tagsStreamController.add(EntitiesLoadInProgress<TagEntity>());
        await Future.delayed(const Duration(milliseconds: 50));

        // Second success - should NOT trigger (already took 1)
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscription', id: 1, modified: 2000, accountId: 1, originId: 100),
        ]));
        await Future.delayed(const Duration(milliseconds: 100));
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
        // No second check even after LoadInProgress -> LoadSuccess cycle
      ],
      verify: (_) {
        // Service should only be called once, not twice
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );
  });

  group('SubscriptionUpdatesBloc - ReplicationBloc Listener', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'triggers check when ReplicationSuccess is emitted',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // Simulate ReplicationSuccess event
        replicationStreamController.add(ReplicationSuccess());
        await Future.delayed(const Duration(milliseconds: 100));
      },
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
      ],
      verify: (_) {
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'does not trigger check on ReplicationFailure',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // Simulate ReplicationFailure event
        replicationStreamController.add(ReplicationFailure({'error': ['Failed']}));
        await Future.delayed(const Duration(milliseconds: 100));
      },
      expect: () => [],
      verify: (_) {
        // Service should not be called on failure
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'does not trigger check on ReplicationInProgress',
      build: () {
        final subscriptionTag = TagEntity(
          'Subscribed Collection',
          id: 1,
          modified: 1000,
          accountId: 1,
          originId: 100,
        );

        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadSuccess<TagEntity>([subscriptionTag]),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // Simulate ReplicationInProgress event
        replicationStreamController.add(ReplicationInProgress());
        await Future.delayed(const Duration(milliseconds: 100));
      },
      expect: () => [],
      verify: (_) {
        // Service should not be called while replication is in progress
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );
  });

  group('SubscriptionUpdatesBloc - Wait for Tags Load', () {
    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'waits for tags to load before checking subscriptions',
      build: () {
        // Start with loading state - tags not yet available
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadInProgress<TagEntity>(),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck());
        // Simulate tags loading after 100ms (race condition scenario)
        await Future.delayed(const Duration(milliseconds: 100));
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscribed Collection', id: 1, modified: 1000, accountId: 1, originId: 100),
        ]));
      },
      wait: const Duration(milliseconds: 300),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
      ],
      verify: (_) {
        // Service called only after tags loaded
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'ReplicationSuccess triggers check that waits for delayed tag loading',
      build: () {
        // This tests the exact bug: ReplicationSuccess fires before tags load
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadInProgress<TagEntity>(),
        );
        when(() => mockSubscriptionService.checkAllForUpdates(any()))
            .thenAnswer((_) async => {1: true});

        return SubscriptionUpdatesBloc();
      },
      act: (bloc) async {
        // ReplicationSuccess fires while tags are still loading
        // (simulates account switch where replication completes before tags)
        replicationStreamController.add(ReplicationSuccess());
        // Tags load 100ms later
        await Future.delayed(const Duration(milliseconds: 100));
        tagsStreamController.add(EntitiesLoadSuccess<TagEntity>([
          TagEntity('Subscribed Collection', id: 1, modified: 1000, accountId: 1, originId: 100),
        ]));
      },
      wait: const Duration(milliseconds: 300),
      expect: () => [
        const SubscriptionUpdatesChecking(),
        const SubscriptionUpdatesAvailable({1: true}, 1),
      ],
      verify: (_) {
        verify(() => mockSubscriptionService.checkAllForUpdates(any())).called(1);
      },
    );

    blocTest<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      'emits None and skips check when tags do not load within timeout',
      build: () {
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadInProgress<TagEntity>(),
        );

        final bloc = SubscriptionUpdatesBloc();
        // Use short timeout for testing (instead of 10 seconds)
        bloc.tagsLoadTimeout = const Duration(milliseconds: 100);
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const SubscriptionUpdatesCheck());
        // Do not emit any tags - let timeout occur
      },
      wait: const Duration(milliseconds: 200),
      expect: () => [
        const SubscriptionUpdatesNone(),
      ],
      verify: (_) {
        // Service never called because timeout occurred
        verifyNever(() => mockSubscriptionService.checkAllForUpdates(any()));
      },
    );
  });
}
