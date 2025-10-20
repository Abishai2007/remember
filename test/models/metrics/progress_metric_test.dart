import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/models/metrics/progress_metric.dart';

void main() {
  group('ProgressMetricV1', () {
    test('fromJson parses valid data correctly', () {
      final json = {
        'percentage': 72.5,
        'words_memorized': 1450,
        'total_words': 2000,
      };

      final metric = ProgressMetricV1.fromJson(json);

      expect(metric.percentage, 72.5);
      expect(metric.wordsMemorized, 1450);
      expect(metric.totalWords, 2000);
    });

    test('fromJson handles integer percentage', () {
      final json = {
        'percentage': 72,
        'words_memorized': 1440,
        'total_words': 2000,
      };

      final metric = ProgressMetricV1.fromJson(json);

      expect(metric.percentage, 72.0);
      expect(metric.wordsMemorized, 1440);
      expect(metric.totalWords, 2000);
    });

    test('toJson serializes correctly', () {
      const metric = ProgressMetricV1(
        percentage: 72.5,
        wordsMemorized: 1450,
        totalWords: 2000,
      );

      final json = metric.toJson();

      expect(json['percentage'], 72.5);
      expect(json['words_memorized'], 1450);
      expect(json['total_words'], 2000);
    });

    test('equality works correctly', () {
      const metric1 = ProgressMetricV1(
        percentage: 72.5,
        wordsMemorized: 1450,
        totalWords: 2000,
      );

      const metric2 = ProgressMetricV1(
        percentage: 72.5,
        wordsMemorized: 1450,
        totalWords: 2000,
      );

      const metric3 = ProgressMetricV1(
        percentage: 50.0,
        wordsMemorized: 1000,
        totalWords: 2000,
      );

      expect(metric1, equals(metric2));
      expect(metric1, isNot(equals(metric3)));
    });

    test('toString returns readable format', () {
      const metric = ProgressMetricV1(
        percentage: 72.5,
        wordsMemorized: 1450,
        totalWords: 2000,
      );

      final str = metric.toString();

      expect(str, contains('72.5'));
      expect(str, contains('1450'));
      expect(str, contains('2000'));
    });
  });
}
