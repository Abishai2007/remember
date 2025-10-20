import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/models/metrics/metrics_response.dart';
import 'package:remem_me/models/metrics/collection_metrics.dart';
import 'package:remem_me/models/metrics/progress_metric.dart';

void main() {
  group('MetricsResponse', () {
    test('fromJson parses with known metrics', () {
      final json = {
        'subscriber_count': 125,
        'metrics': {
          'progress_v1': {
            'percentage': 72.5,
            'words_memorized': 1450,
            'total_words': 2000,
          },
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.subscriberCount, 125);
      expect(response.metrics, isNotNull);
      expect(response.metrics!.progressV1, isNotNull);
      expect(response.metrics!.progressV1!.percentage, 72.5);
      expect(response.hasUnknownMetrics, false);
    });

    test('fromJson handles null metrics', () {
      final json = {
        'subscriber_count': 0,
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.subscriberCount, 0);
      expect(response.metrics, isNull);
      expect(response.hasUnknownMetrics, false);
    });

    test('fromJson detects unknown metrics', () {
      final json = {
        'subscriber_count': 125,
        'metrics': {
          'progress_v1': {
            'percentage': 72.5,
            'words_memorized': 1450,
            'total_words': 2000,
          },
          'new_metric_v2': {
            'some_data': 'value',
          },
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.subscriberCount, 125);
      expect(response.metrics, isNotNull);
      expect(response.hasUnknownMetrics, true);
    });

    test('fromJson handles only unknown metrics', () {
      final json = {
        'subscriber_count': 125,
        'metrics': {
          'future_metric_v3': {
            'data': 'value',
          },
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.subscriberCount, 125);
      expect(response.metrics, isNotNull);
      expect(response.metrics!.progressV1, isNull);
      expect(response.hasUnknownMetrics, true);
    });

    test('fromJson with empty metrics object', () {
      final json = {
        'subscriber_count': 125,
        'metrics': <String, dynamic>{},
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.subscriberCount, 125);
      expect(response.metrics, isNotNull);
      expect(response.hasUnknownMetrics, false);
    });

    test('toJson serializes correctly', () {
      const response = MetricsResponse(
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

      final json = response.toJson();

      expect(json['subscriber_count'], 125);
      expect(json['metrics'], isNotNull);
      expect(json['metrics']['progress_v1'], isNotNull);
    });

    test('toJson serializes without metrics', () {
      const response = MetricsResponse(
        subscriberCount: 0,
      );

      final json = response.toJson();

      expect(json['subscriber_count'], 0);
      expect(json.containsKey('metrics'), false);
    });

    test('equality works correctly', () {
      const response1 = MetricsResponse(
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

      const response2 = MetricsResponse(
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

      const response3 = MetricsResponse(
        subscriberCount: 100,
        metrics: CollectionMetrics(
          progressV1: ProgressMetricV1(
            percentage: 72.5,
            wordsMemorized: 1450,
            totalWords: 2000,
          ),
        ),
        hasUnknownMetrics: false,
      );

      expect(response1, equals(response2));
      expect(response1, isNot(equals(response3)));
    });
  });
}
