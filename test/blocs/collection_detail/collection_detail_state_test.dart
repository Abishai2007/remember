import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/blocs/collection_detail/collection_detail.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/metrics/metrics.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

void main() {
  group('CollectionDetailLoadSuccess state', () {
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

    test('metricsLoaded returns true when metricsResponse is not null', () {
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
        testCollection,
        metricsResponse: metrics,
      );

      expect(state.metricsLoaded, true);
      expect(state.metricsResponse, metrics);
      expect(state.metricsResponse!.subscriberCount, 125);
      expect(state.metricsResponse!.metrics!.progressV1!.percentage, 72.5);
    });

    test('metricsLoaded returns false when metricsResponse is null', () {
      final state = CollectionDetailLoadSuccess(testCollection);

      expect(state.metricsLoaded, false);
      expect(state.metricsResponse, null);
    });

    test('copyWith updates metricsResponse', () {
      final state1 = CollectionDetailLoadSuccess(testCollection);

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

      final state2 = state1.copyWith(metricsResponse: () => metrics);

      expect(state1.metricsLoaded, false);
      expect(state2.metricsLoaded, true);
      expect(state2.metricsResponse, metrics);
    });

    test('copyWith can explicitly set metricsResponse to null', () {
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

      final stateWithMetrics = CollectionDetailLoadSuccess(
        testCollection,
        metricsResponse: metrics,
      );

      // Can explicitly clear metrics by passing null
      final stateCleared = stateWithMetrics.copyWith(metricsResponse: () => null);

      expect(stateWithMetrics.metricsLoaded, true);
      expect(stateCleared.metricsLoaded, false);
      expect(stateCleared.metricsResponse, isNull);
    });

    test('equality includes metricsResponse', () {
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

      final state1 = CollectionDetailLoadSuccess(
        testCollection,
        metricsResponse: metrics,
      );

      final state2 = CollectionDetailLoadSuccess(
        testCollection,
        metricsResponse: metrics,
      );

      final state3 = CollectionDetailLoadSuccess(testCollection);

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });

    test('isLoadingMetrics defaults to false', () {
      final state = CollectionDetailLoadSuccess(testCollection);

      expect(state.isLoadingMetrics, false);
    });

    test('can be set to true', () {
      final state = CollectionDetailLoadSuccess(
        testCollection,
        isLoadingMetrics: true,
      );

      expect(state.isLoadingMetrics, true);
    });

    test('copyWith can toggle isLoadingMetrics', () {
      final state1 = CollectionDetailLoadSuccess(testCollection);
      final state2 = state1.copyWith(isLoadingMetrics: () => true);
      final state3 = state2.copyWith(isLoadingMetrics: () => false);

      expect(state1.isLoadingMetrics, false);
      expect(state2.isLoadingMetrics, true);
      expect(state3.isLoadingMetrics, false);
    });

    test('equality includes isLoadingMetrics', () {
      final state1 = CollectionDetailLoadSuccess(
        testCollection,
        isLoadingMetrics: false,
      );

      final state2 = CollectionDetailLoadSuccess(
        testCollection,
        isLoadingMetrics: false,
      );

      final state3 = CollectionDetailLoadSuccess(
        testCollection,
        isLoadingMetrics: true,
      );

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('CollectionMetricsFetched event', () {
    test('creates event with collection ID', () {
      const event = CollectionMetricsFetched(123);

      expect(event.collectionId, 123);
    });

    test('equality works correctly', () {
      const event1 = CollectionMetricsFetched(123);
      const event2 = CollectionMetricsFetched(123);
      const event3 = CollectionMetricsFetched(456);

      expect(event1, equals(event2));
      expect(event1, isNot(equals(event3)));
    });
  });
}
