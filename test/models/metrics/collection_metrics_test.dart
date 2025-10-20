import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/models/metrics/collection_metrics.dart';
import 'package:remem_me/models/metrics/progress_metric.dart';

void main() {
  group('CollectionMetrics', () {
    test('fromJson parses with progress_v1', () {
      final json = {
        'progress_v1': {
          'percentage': 72.5,
          'words_memorized': 1450,
          'total_words': 2000,
        },
      };

      final metrics = CollectionMetrics.fromJson(json);

      expect(metrics.progressV1, isNotNull);
      expect(metrics.progressV1!.percentage, 72.5);
      expect(metrics.progressV1!.wordsMemorized, 1450);
      expect(metrics.progressV1!.totalWords, 2000);
    });

    test('fromJson handles null progress_v1', () {
      final json = <String, dynamic>{};

      final metrics = CollectionMetrics.fromJson(json);

      expect(metrics.progressV1, isNull);
    });

    test('fromJson handles explicit null progress_v1', () {
      final json = {
        'progress_v1': null,
      };

      final metrics = CollectionMetrics.fromJson(json);

      expect(metrics.progressV1, isNull);
    });

    test('toJson serializes correctly with progress', () {
      const metrics = CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 72.5,
          wordsMemorized: 1450,
          totalWords: 2000,
        ),
      );

      final json = metrics.toJson();

      expect(json['progress_v1'], isNotNull);
      expect(json['progress_v1']['percentage'], 72.5);
    });

    test('toJson serializes correctly without progress', () {
      const metrics = CollectionMetrics();

      final json = metrics.toJson();

      expect(json.containsKey('progress_v1'), false);
    });

    test('hasProgress returns true when progressV1 exists', () {
      const metrics = CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 72.5,
          wordsMemorized: 1450,
          totalWords: 2000,
        ),
      );

      expect(metrics.hasProgress, true);
      expect(metrics.hasAnyMetrics, true);
    });

    test('hasProgress returns false when progressV1 is null', () {
      const metrics = CollectionMetrics();

      expect(metrics.hasProgress, false);
      expect(metrics.hasAnyMetrics, false);
    });

    test('equality works correctly', () {
      const metrics1 = CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 72.5,
          wordsMemorized: 1450,
          totalWords: 2000,
        ),
      );

      const metrics2 = CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 72.5,
          wordsMemorized: 1450,
          totalWords: 2000,
        ),
      );

      const metrics3 = CollectionMetrics(
        progressV1: ProgressMetricV1(
          percentage: 50.0,
          wordsMemorized: 1000,
          totalWords: 2000,
        ),
      );

      const metrics4 = CollectionMetrics();

      expect(metrics1, equals(metrics2));
      expect(metrics1, isNot(equals(metrics3)));
      expect(metrics1, isNot(equals(metrics4)));
    });
  });
}
