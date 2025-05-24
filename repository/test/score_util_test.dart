import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';

class MockDateService extends Mock implements DateService {}

// Mock class for Settings
class MockSettings extends Mock implements Settings {}

// Fake class for ScoreEntity to avoid dependency issues during test setup
class FakeScoreEntity extends Fake implements ScoreEntity {}

void main() {
  late MockSettings mockSettings;
  late MockDateService mockDateService;

  setUpAll(() {
    // Register fallback value with a fake entity instead of a real one
    registerFallbackValue(FakeScoreEntity());
    mockSettings = MockSettings();
    when(() => mockSettings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(mockSettings);
    mockDateService = MockDateService();
    when(() => mockDateService.today).thenReturn(LocalDate(2024, 5, 15));
    I.registerSingleton<DateService>(mockDateService);
  });

  // Tests for getStreak method
  group('getStreak', () {
    test('should return null when scores list is empty', () {
      final result =
          ScoreUtil.getStreak((scores: [], today: mockDateService.today));
      expect(result, isNull);
    });

    test('should return null when latest date is not yesterday or today', () {
      // Setup a date that's more than 1 day before "today"
      final tooOldDate = mockDateService.today - 2;
      final scores = [
        ScoreEntity(vkey: 'v1', date: tooOldDate, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNull);
    });

    test('should count consecutive days correctly', () {
      // Set today's date for the test
      final today = mockDateService.today;

      // Create scores for 3 consecutive days (today, yesterday, and 2 days ago)
      final scores = [
        ScoreEntity(vkey: 'v1', date: today - 2, accountId: 1, change: 1),
        ScoreEntity(vkey: 'v1', date: today - 1, accountId: 1, change: 1),
        ScoreEntity(vkey: 'v1', date: today, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNotNull);
      expect(result?.vkey, equals('days'));
      expect(result?.date, equals(today));
      expect(result?.change, equals(3)); // 3 consecutive days
    });

    test('should handle non-consecutive days', () {
      final today = mockDateService.today;

      // Create scores with a gap in the sequence
      final scores = [
        ScoreEntity(vkey: 'v1', date: today - 3, accountId: 1, change: 1),
        // Gap here
        ScoreEntity(vkey: 'v1', date: today - 1, accountId: 1, change: 1),
        ScoreEntity(vkey: 'v1', date: today, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNotNull);
      expect(result?.change, equals(2)); // Only the last 2 days are consecutive
    });

    test('should handle merged streaks with days key', () {
      final today = mockDateService.today;

      // Create scores with a merged streak
      final scores = [
        // An older merged streak of 5 days
        ScoreEntity(vkey: 'days', date: today - 2, accountId: 1, change: 5),
        // Recent activities continuing the streak
        ScoreEntity(vkey: 'v1', date: today - 1, accountId: 1, change: 1),
        ScoreEntity(vkey: 'v1', date: today, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNotNull);
      expect(result?.vkey, equals('days'));
      expect(result?.date, equals(today));
      expect(result?.change, equals(7)); // 5 from merged streak + 2 recent days
    });

    test('should work with today only', () {
      final today = mockDateService.today;

      final scores = [
        ScoreEntity(vkey: 'v1', date: today, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNotNull);
      expect(result?.change, equals(1)); // Just today
    });

    test('should work with yesterday and today', () {
      final today = mockDateService.today;

      final scores = [
        ScoreEntity(vkey: 'v1', date: today - 1, accountId: 1, change: 1),
        ScoreEntity(vkey: 'v1', date: today, accountId: 1, change: 1),
      ];

      final result =
          ScoreUtil.getStreak((scores: scores, today: mockDateService.today));
      expect(result, isNotNull);
      expect(result?.change, equals(2)); // Yesterday and today
    });
  });

  group('ScoreUtil', () {
    // Test data that will be created after dependency injection is set up
    late List<ScoreEntity> multipleScoresPerDay;
    late List<ScoreEntity> brokenStreakScores;
    late List<ScoreEntity> deletedScoresTest;
    late LocalDate today;
    final accountId = 123;

    setUp(() {
      // Set up test data after Settings is properly injected
      today = LocalDate(2024, 5, 15);

      // Create test data for multiple scores per day test - sorted by date (oldest first)
      multipleScoresPerDay = [
        // Day 4 - multiple scores (oldest first)
        ScoreEntity(
            accountId: accountId, date: today - 3, vkey: 'verse5', change: 25),
        ScoreEntity(
            accountId: accountId, date: today - 3, vkey: 'verse6', change: 5),

        // Day 3 - single score
        ScoreEntity(
            accountId: accountId, date: today - 2, vkey: 'verse4', change: 30),

        // Day 2 (yesterday) - multiple scores
        ScoreEntity(
            accountId: accountId, date: today - 1, vkey: 'verse1', change: 5),
        ScoreEntity(
            accountId: accountId, date: today - 1, vkey: 'verse3', change: 20),

        // Day 1 (today) - multiple scores
        ScoreEntity(
            accountId: accountId, date: today, vkey: 'verse1', change: 10),
        ScoreEntity(
            accountId: accountId, date: today, vkey: 'verse2', change: 15),
      ];

      // Create test data for broken streak test - sorted by date (oldest first)
      brokenStreakScores = [
        // 3 days ago - multiple scores
        ScoreEntity(
            accountId: accountId, date: today - 3, vkey: 'verse4', change: 5),
        ScoreEntity(
            accountId: accountId, date: today - 3, vkey: 'verse5', change: 10),

        // Gap - No scores for today - 2

        // Yesterday
        ScoreEntity(
            accountId: accountId, date: today - 1, vkey: 'verse3', change: 20),

        // Today
        ScoreEntity(
            accountId: accountId, date: today, vkey: 'verse1', change: 10),
        ScoreEntity(
            accountId: accountId, date: today, vkey: 'verse2', change: 15),
      ];

      // Create test data for deleted scores test - sorted by date (oldest first)
      deletedScoresTest = [
        // 3 days ago
        ScoreEntity(
            accountId: accountId, date: today - 3, vkey: 'verse6', change: 25),

        // 2 days ago - all scores are deleted
        ScoreEntity(
            accountId: accountId,
            date: today - 2,
            vkey: 'verse5',
            change: 30,
            deleted: true),

        // Yesterday - all scores are valid
        ScoreEntity(
            accountId: accountId, date: today - 1, vkey: 'verse3', change: 20),
        ScoreEntity(
            accountId: accountId, date: today - 1, vkey: 'verse4', change: 5),

        // Today - multiple scores, one deleted
        ScoreEntity(
            accountId: accountId, date: today, vkey: 'verse1', change: 10),
        ScoreEntity(
            accountId: accountId,
            date: today,
            vkey: 'verse2',
            change: 15,
            deleted: true),
      ];
    });

    test('getStreak correctly handles multiple scores per day', () {
      // Act
      final streak =
          ScoreUtil.getStreak((scores: multipleScoresPerDay, today: today));

      // Assert
      expect(streak, isNotNull);
      // Should count 4 days in the streak regardless of multiple scores per day
      expect(streak!.change, 4);
      expect(streak.vkey, 'days');
      expect(streak.date, today);

      // Additional validation using scoreDays to confirm day aggregation
      final scoreDays = ScoreUtil.scoreDays(multipleScoresPerDay);
      expect(scoreDays.length, 4); // Should have 4 unique days
      expect(scoreDays[today.formatIso()]?.change, 25); // Sum of day 1 scores
      expect(scoreDays[(today - 1).formatIso()]?.change,
          25); // Sum of day 2 scores
      expect(scoreDays[(today - 2).formatIso()]?.change, 30); // Day 3 score
      expect(scoreDays[(today - 3).formatIso()]?.change,
          30); // Sum of day 4 scores
    });

    test('getStreak handles broken streak with multiple scores per day', () {
      // Act
      final streak =
          ScoreUtil.getStreak((scores: brokenStreakScores, today: today));

      // Assert
      expect(streak, isNotNull);
      // Should only count today and yesterday (2 days) due to the gap
      expect(streak!.change, 2);
      expect(streak.vkey, 'days');
      expect(streak.date, today);
    });

    test('getStreak handles deleted scores correctly', () {
      // Act
      final streak =
          ScoreUtil.getStreak((scores: deletedScoresTest, today: today));

      // Assert
      expect(streak, isNotNull);
      // Should only count today and yesterday (2 days) as the day before has only deleted scores
      expect(streak!.change, 2);
      expect(streak.vkey, 'days');
      expect(streak.date, today);
    });
  });
}
