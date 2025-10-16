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

void main() {
  late MockSubscriptionService mockSubscriptionService;
  late MockTagsBloc mockTagsBloc;
  late MockSettings mockSettings;
  late StreamController<EntitiesState<TagEntity>> tagsStreamController;

  setUp(() {
    mockSubscriptionService = MockSubscriptionService();
    mockTagsBloc = MockTagsBloc();
    mockSettings = MockSettings();
    tagsStreamController = StreamController<EntitiesState<TagEntity>>.broadcast();

    when(() => mockSettings.deviceId).thenReturn(1);
    // Mock TagsBloc stream to prevent subscription errors in BLoC constructor
    when(() => mockTagsBloc.stream).thenAnswer((_) => tagsStreamController.stream);

    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<SubscriptionService>(mockSubscriptionService);
    I.registerSingleton<TagsBloc>(mockTagsBloc);
  });

  tearDown(() {
    tagsStreamController.close();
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
      'gracefully handles service exception via PlatformChannelGuard',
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
        // PlatformChannelGuard catches exception and returns fallbackValue ({}),
        // so we get None instead of Error (graceful degradation)
        const SubscriptionUpdatesNone(),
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
      'handles TagsBloc not loaded state',
      build: () {
        when(() => mockTagsBloc.state).thenReturn(
          EntitiesLoadInProgress<TagEntity>(),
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
  });
}
