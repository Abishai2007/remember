import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

void main() {
  group('ScoreService.markOldScoresAsDeleted', () {
    late ScoreService scoreService;
    late LocalDate mockToday;

    setUpAll(() {
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      I.registerSingleton<Settings>(settings);
      
      scoreService = ScoreService();
      mockToday = LocalDate(2024, 5, 30);
    });

    tearDownAll(() {
      I.reset();
    });

    test('marks scores on or before cutoff date as deleted', () async {
      // Given: A cutoff date and scores around that date
      final cutoffDate = mockToday - 7; // 2024-05-23
      final scores = [
        ScoreEntity(
          vkey: 'verse1',
          date: cutoffDate - 3, // Before cutoff - should be deleted
          change: 10,
          accountId: 1,
          id: 1,
        ),
        ScoreEntity(
          vkey: 'verse2',
          date: cutoffDate - 1, // Before cutoff - should be deleted
          change: 20,
          accountId: 1,
          id: 2,
        ),
        ScoreEntity(
          vkey: 'verse3',
          date: cutoffDate, // On cutoff - should be deleted
          change: 30,
          accountId: 1,
          id: 3,
        ),
        ScoreEntity(
          vkey: 'verse4',
          date: cutoffDate + 1, // After cutoff - should NOT be included
          change: 40,
          accountId: 1,
          id: 4,
        ),
        ScoreEntity(
          vkey: 'verse5',
          date: cutoffDate + 2, // After cutoff - should NOT be included
          change: 50,
          accountId: 1,
          id: 5,
        ),
      ];

      // When: Calling markOldScoresAsDeleted
      final result = await scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should return 3 deleted scores (on or before cutoff)
      expect(result.length, equals(3));
      expect(result.map((s) => s.id).toList(), equals([1, 2, 3]));
      expect(result.every((s) => s.deleted), isTrue);
      
      // Verify original data is preserved except for deleted flag
      expect(result[0].vkey, equals('verse1'));
      expect(result[0].change, equals(10));
      expect(result[1].vkey, equals('verse2'));
      expect(result[1].change, equals(20));
      expect(result[2].vkey, equals('verse3'));
      expect(result[2].change, equals(30));
    });

    test('returns empty list when no scores match cutoff date', () async {
      // Given: All scores are after cutoff date
      final cutoffDate = mockToday - 10;
      final scores = [
        ScoreEntity(
          vkey: 'verse1',
          date: cutoffDate + 5, // After cutoff
          change: 10,
          accountId: 1,
          id: 1,
        ),
        ScoreEntity(
          vkey: 'verse2',
          date: cutoffDate + 3, // After cutoff
          change: 20,
          accountId: 1,
          id: 2,
        ),
      ];

      // When: Calling markOldScoresAsDeleted
      final result = await scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should return empty list
      expect(result, isEmpty);
    });

    test('returns empty list when input is empty', () async {
      // Given: Empty scores list
      final cutoffDate = mockToday - 7;
      final scores = <ScoreEntity>[];

      // When: Calling markOldScoresAsDeleted
      final result = await scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should return empty list
      expect(result, isEmpty);
    });

    test('handles exact cutoff date correctly', () async {
      // Given: Scores exactly on cutoff date
      final cutoffDate = mockToday - 7;
      final scores = [
        ScoreEntity(
          vkey: 'verse1',
          date: cutoffDate, // Exactly on cutoff - should be deleted
          change: 10,
          accountId: 1,
          id: 1,
        ),
      ];

      // When: Calling markOldScoresAsDeleted
      final result = await scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should include the score exactly on cutoff date
      expect(result.length, equals(1));
      expect(result[0].id, equals(1));
      expect(result[0].deleted, isTrue);
    });
  });
}