import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/paths/paths.dart';

void main() {
  group('CollectionMetricsPath', () {
    test('matches() returns true for /collections/{id}/metrics', () {
      final uri = Uri.parse('/collections/123/metrics');
      expect(CollectionMetricsPath.matches(uri), isTrue);
    });

    test('matches() returns false for /collections/{id}', () {
      final uri = Uri.parse('/collections/123');
      expect(CollectionMetricsPath.matches(uri), isFalse);
    });

    test('matches() returns false for /collections/{id}/{verseId}', () {
      final uri = Uri.parse('/collections/123/456');
      expect(CollectionMetricsPath.matches(uri), isFalse);
    });

    test('matches() returns false for /collections/{id}/study', () {
      final uri = Uri.parse('/collections/123/456/study');
      expect(CollectionMetricsPath.matches(uri), isFalse);
    });

    test('fromUri() parses collection id correctly', () {
      final uri = Uri.parse('/collections/999/metrics');
      final path = CollectionMetricsPath.fromUri(uri);
      expect(path.id, equals(999));
    });

    test('toString() generates correct URL', () {
      final path = CollectionMetricsPath(id: 42);
      expect(path.toString(), equals('/collections/42/metrics'));
    });

    test('segment returns correct format', () {
      final path = CollectionMetricsPath(id: 123);
      expect(path.segment, equals('123/metrics'));
    });

    test('takes precedence over CollectionFlashcardPath in fromUri', () {
      final uri = Uri.parse('/collections/123/metrics');
      final path = CollectionsPath.fromUri(uri);

      expect(path, isA<CollectionMetricsPath>());
      expect(path is CollectionFlashcardPath, isFalse);
      expect((path as CollectionMetricsPath).id, equals(123));
    });

    test('does not match when "metrics" is a numeric verseId', () {
      // This verifies /collections/123/456 is NOT parsed as metrics
      final uri = Uri.parse('/collections/123/456');
      final path = CollectionsPath.fromUri(uri);

      expect(path, isA<CollectionFlashcardPath>());
      expect(path is CollectionMetricsPath, isFalse);
    });

    test('props includes id and parent for equality', () {
      final path1 = CollectionMetricsPath(id: 123);
      final path2 = CollectionMetricsPath(id: 123);
      final path3 = CollectionMetricsPath(id: 456);

      expect(path1, equals(path2));
      expect(path1, isNot(equals(path3)));
    });

    test('is a subclass of CollectionDetailPath', () {
      final path = CollectionMetricsPath(id: 123);
      expect(path, isA<CollectionDetailPath>());
    });

    test('parent property returns CollectionsPath', () {
      final path = CollectionMetricsPath(id: 123);
      expect(path.parent, isA<CollectionsPath>());
    });
  });

  group('Route Precedence', () {
    test('CollectionStudyPath has highest precedence (4 segments)', () {
      final uri = Uri.parse('/collections/123/456/study');
      final path = CollectionsPath.fromUri(uri);
      expect(path, isA<CollectionStudyPath>());
    });

    test('CollectionMetricsPath precedes CollectionFlashcardPath (both 3 segments)', () {
      // Critical test: ensures route order is correct
      final metricsUri = Uri.parse('/collections/123/metrics');
      final flashcardUri = Uri.parse('/collections/123/789');

      final metricsPath = CollectionsPath.fromUri(metricsUri);
      final flashcardPath = CollectionsPath.fromUri(flashcardUri);

      expect(metricsPath, isA<CollectionMetricsPath>());
      expect(flashcardPath, isA<CollectionFlashcardPath>());
      expect(flashcardPath is CollectionMetricsPath, isFalse);
    });

    test('CollectionDetailPath matches base route (2 segments)', () {
      final uri = Uri.parse('/collections/123');
      final path = CollectionsPath.fromUri(uri);

      expect(path, isA<CollectionDetailPath>());
      expect(path is CollectionMetricsPath, isFalse);
      expect(path is CollectionFlashcardPath, isFalse);
    });
  });
}
