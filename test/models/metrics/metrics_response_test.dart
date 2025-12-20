import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/models/metrics/metrics_response.dart';
import 'package:remem_me/models/metrics/collection_metrics.dart';
import 'package:remem_me/models/metrics/progress_metric.dart';

void main() {
  group('MetricsResponse', () {
    test('fromJson parses with known metrics (flat structure)', () {
      final json = {
        'progress_v1': {
          'percentage': 72.5,
          'words_memorized': 1450,
          'total_words': 2000,
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.metrics, isNotNull);
      expect(response.metrics!.progressV1, isNotNull);
      expect(response.metrics!.progressV1!.percentage, 72.5);
      expect(response.hasUnknownMetrics, false);
    });

    test('fromJson handles empty flat structure', () {
      final json = <String, dynamic>{};

      final response = MetricsResponse.fromJson(json);

      expect(response.metrics, isNotNull);
      expect(response.metrics!.progressV1, isNull);
      expect(response.hasUnknownMetrics, false);
    });

    test('fromJson detects unknown metrics (flat structure)', () {
      final json = {
        'progress_v1': {
          'percentage': 72.5,
          'words_memorized': 1450,
          'total_words': 2000,
        },
        'new_metric_v2': {
          'some_data': 'value',
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.metrics, isNotNull);
      expect(response.hasUnknownMetrics, true);
    });

    test('fromJson handles only unknown metrics (flat structure)', () {
      final json = {
        'future_metric_v3': {
          'data': 'value',
        },
      };

      final response = MetricsResponse.fromJson(json);

      expect(response.metrics, isNotNull);
      expect(response.metrics!.progressV1, isNull);
      expect(response.hasUnknownMetrics, true);
    });

    test('fromJson with empty flat object', () {
      final json = <String, dynamic>{};

      final response = MetricsResponse.fromJson(json);

      expect(response.metrics, isNotNull);
      expect(response.hasUnknownMetrics, false);
    });

    test('equality works correctly', () {
      const response1 = MetricsResponse(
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
        metrics: CollectionMetrics(
          progressV1: ProgressMetricV1(
            percentage: 50.0,
            wordsMemorized: 1000,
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
