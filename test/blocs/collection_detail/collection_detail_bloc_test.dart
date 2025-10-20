import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/collection_detail/collection_detail.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/metrics/metrics.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';

class MockCollectionService extends Mock implements CollectionService {}
class MockMessageService extends Mock implements MessageService {}
class MockNavigationCubit extends Mock implements NavigationCubit {}
class MockCurrentAccount extends Mock implements CurrentAccount {}
class MockTagsBloc extends Mock implements TagsBloc {}
class MockVersesBloc extends Mock implements VersesBloc {}
class MockAccountsBloc extends Mock implements AccountsBloc {}
class MockSettings extends Mock implements Settings {}
class MockL10n extends Mock implements L10n {}

void main() {
  late CollectionService mockCollectionService;
  late MessageService mockMessageService;
  late NavigationCubit mockNavigationCubit;
  late CurrentAccount mockCurrentAccount;

  setUpAll(() {
    registerFallbackValue(const CollectionMetricsFetched(0));
  });

  setUp(() {
    mockCollectionService = MockCollectionService();
    mockMessageService = MockMessageService();
    mockNavigationCubit = MockNavigationCubit();
    mockCurrentAccount = MockCurrentAccount();

    // Setup GetIt dependencies
    I.reset(dispose: false);
    I.registerSingleton<CollectionService>(mockCollectionService);
    I.registerSingleton<MessageService>(mockMessageService);
    I.registerSingleton<NavigationCubit>(mockNavigationCubit);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<TagsBloc>(MockTagsBloc());
    I.registerSingleton<VersesBloc>(MockVersesBloc());
    I.registerSingleton<AccountsBloc>(MockAccountsBloc());
    I.registerSingleton<Settings>(MockSettings());
    I.registerSingleton<L10n>(MockL10n());

    // Setup navigation stream
    when(() => mockNavigationCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockNavigationCubit.state).thenReturn(const CollectionsPath());

    // Setup current account
    when(() => mockCurrentAccount.setPublisher(any())).thenAnswer((_) async => {});

    // Setup message service
    when(() => mockMessageService.warn(any())).thenReturn(null);
  });

  tearDown(() {
    I.reset(dispose: false);
  });

  group('CollectionMetricsFetched', () {
    final testCollection = Collection(
      123,
      'test-label',
      'Test Collection',
      description: 'Test description',
      publisher: Publisher(
        456,
        'Publisher Name',
        language: const Locale('en'),
        langRef: const Locale('en'),
        referenceIncluded: true,
        topicPreferred: false,
        canon: Canon.protestant,
        fontType: FontType.Sans,
      ),
      created: LocalDate(2024, 1, 1),
      modified: 1704067200,
      verses: [],
    );

    final successState = CollectionDetailLoadSuccess(testCollection);

    final testMetricsResponse = const MetricsResponse(
      subscriberCount: 125,
      metrics: CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 72.5,
          wordsMemorized: 1450,
          totalWords: 2000,
        ),
      ),
      hasUnknownMetrics: false,
    );

    blocTest<CollectionDetailBloc, CollectionDetailState>(
      'emits state with metrics when fetchMetrics succeeds',
      build: () {
        when(() => mockCollectionService.fetchMetrics(123))
            .thenAnswer((_) async => testMetricsResponse);
        return CollectionDetailBloc();
      },
      seed: () => successState,
      act: (bloc) => bloc.add(const CollectionMetricsFetched(123)),
      expect: () => [
        successState.copyWith(metricsResponse: testMetricsResponse),
      ],
      verify: (_) {
        verify(() => mockCollectionService.fetchMetrics(123)).called(1);
      },
    );

    blocTest<CollectionDetailBloc, CollectionDetailState>(
      'emits state with null metrics when HTTP 204 (no subscribers)',
      build: () {
        when(() => mockCollectionService.fetchMetrics(123))
            .thenAnswer((_) async => null);
        return CollectionDetailBloc();
      },
      seed: () => successState,
      act: (bloc) => bloc.add(const CollectionMetricsFetched(123)),
      expect: () => [
        successState.copyWith(metricsResponse: null),
      ],
      verify: (_) {
        verify(() => mockCollectionService.fetchMetrics(123)).called(1);
      },
    );

    blocTest<CollectionDetailBloc, CollectionDetailState>(
      'handles FetchException and shows warning',
      build: () {
        when(() => mockCollectionService.fetchMetrics(123))
            .thenThrow(FetchException(404, 'Not found'));
        return CollectionDetailBloc();
      },
      seed: () => successState,
      act: (bloc) => bloc.add(const CollectionMetricsFetched(123)),
      expect: () => [],
      verify: (_) {
        verify(() => mockCollectionService.fetchMetrics(123)).called(1);
        verify(() => mockMessageService.warn('Failed to load metrics')).called(1);
      },
    );

    blocTest<CollectionDetailBloc, CollectionDetailState>(
      'handles unexpected errors gracefully',
      build: () {
        when(() => mockCollectionService.fetchMetrics(123))
            .thenThrow(Exception('Network error'));
        return CollectionDetailBloc();
      },
      seed: () => successState,
      act: (bloc) => bloc.add(const CollectionMetricsFetched(123)),
      expect: () => [],
      verify: (_) {
        verify(() => mockCollectionService.fetchMetrics(123)).called(1);
        verify(() => mockMessageService.warn('Failed to load metrics')).called(1);
      },
    );

    blocTest<CollectionDetailBloc, CollectionDetailState>(
      'does nothing when state is not CollectionDetailLoadSuccess',
      build: () {
        return CollectionDetailBloc();
      },
      seed: () => CollectionDetailInitialState(),
      act: (bloc) => bloc.add(const CollectionMetricsFetched(123)),
      expect: () => [],
      verify: (_) {
        verifyNever(() => mockCollectionService.fetchMetrics(any()));
      },
    );
  });

  group('MetricsResponse in state', () {
    test('metricsLoaded returns true when metricsResponse is not null', () {
      final collection = Collection(
        123,
        'test-label',
        'Test Collection',
        description: 'Test description',
        publisher: Publisher(
          456,
          'Publisher',
          language: const Locale('en'),
          langRef: const Locale('en'),
          referenceIncluded: true,
          topicPreferred: false,
          canon: Canon.protestant,
          fontType: FontType.Sans,
        ),
        created: LocalDate(2024, 1, 1),
        modified: 1704067200,
      );

      const metrics = MetricsResponse(
        subscriberCount: 125,
        metrics: CollectionMetrics(
          progressV1: ProgressMetricV1(
            percentage: 72.5,
            wordsMemorized: 1450,
            totalWords: 2000,
          ),
        ),
      );

      final state = CollectionDetailLoadSuccess(
        collection,
        metricsResponse: metrics,
      );

      expect(state.metricsLoaded, true);
      expect(state.metricsResponse, metrics);
    });

    test('metricsLoaded returns false when metricsResponse is null', () {
      final collection = Collection(
        123,
        'test-label',
        'Test Collection',
        description: 'Test description',
        publisher: Publisher(
          456,
          'Publisher',
          language: const Locale('en'),
          langRef: const Locale('en'),
          referenceIncluded: true,
          topicPreferred: false,
          canon: Canon.protestant,
          fontType: FontType.Sans,
        ),
        created: LocalDate(2024, 1, 1),
        modified: 1704067200,
      );

      final state = CollectionDetailLoadSuccess(collection);

      expect(state.metricsLoaded, false);
      expect(state.metricsResponse, null);
    });
  });
}
