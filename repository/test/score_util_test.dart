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
  late LocalDate testToday;

  setUpAll(() {
    // Register fallback value with a fake entity instead of a real one
    registerFallbackValue(FakeScoreEntity());
    mockSettings = MockSettings();
    when(() => mockSettings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(mockSettings);
    mockDateService = MockDateService();
    testToday = LocalDate(2024, 5, 15);
    when(() => mockDateService.today).thenReturn(testToday);
    I.registerSingleton<DateService>(mockDateService);
  });

  // Helper method to create a basic score entity
  ScoreEntity createScore({
    required LocalDate date,
    required String vkey,
    int change = 1,
    int accountId = 1,
    bool deleted = false,
  }) {
    return ScoreEntity(
      vkey: vkey,
      date: date,
      accountId: accountId,
      change: change,
      deleted: deleted,
    );
  }

  // Helper method to generate high scores
  List<ScoreEntity> generateHighScores({
    required LocalDate startDate,
    required int count,
    required int baseScore,
    required int scoreDecrement,
    String keyPrefix = 'high',
  }) {
    return List.generate(count, (index) {
      return createScore(
        date: startDate - index,
        vkey: '$keyPrefix${index + 1}',
        change: baseScore - (index * scoreDecrement),
      );
    });
  }

  group('ScoreUtil', () {
    // Group for all dayScore and score aggregation related tests
    group('score aggregation', () {
      test('dayScore should sum all scores for a specific day', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'verse2', change: 15),
          createScore(date: today - 1, vkey: 'verse3', change: 5),
        ];

        final result = ScoreUtil.dayScore(scores, today);

        expect(result, 25, reason: 'Should sum only the scores for the specified day');
      });

      test('hasReachedGoal should return true when goal is met', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'verse2', change: 15),
        ];

        final result = ScoreUtil.hasReachedGoal(HasReachedGoalArgs(scores, today, 20));

        expect(result, isTrue, reason: 'Should return true when day score >= goal');
      });

      test('hasReachedGoal should return false when goal is not met', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'verse2', change: 15),
        ];

        final result = ScoreUtil.hasReachedGoal(HasReachedGoalArgs(scores, today, 30));

        expect(result, isFalse, reason: 'Should return false when day score < goal');
      });

      test('hasReachedGoal should return false when goal is 0 or negative', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
        ];

        expect(
          ScoreUtil.hasReachedGoal(HasReachedGoalArgs(scores, today, 0)),
          isFalse,
          reason: 'Should return false when goal is 0'
        );

        expect(
          ScoreUtil.hasReachedGoal(HasReachedGoalArgs(scores, today, -5)),
          isFalse,
          reason: 'Should return false when goal is negative'
        );
      });

      test('scoreDays should aggregate multiple scores per day', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'verse2', change: 15),
          createScore(date: today - 1, vkey: 'verse3', change: 20),
        ];

        final result = ScoreUtil.scoreDays(scores);

        expect(result.length, 2, reason: 'Should have 2 unique days');
        expect(result[today.formatIso()]?.change, 25, reason: 'Today scores should sum to 25');
        expect(result[(today - 1).formatIso()]?.change, 20, reason: 'Yesterday score should be 20');
      });

      test('scoreDays should exclude scores with vkey=days', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'days', change: 5), // This should be excluded
          createScore(date: today - 1, vkey: 'verse3', change: 20),
        ];

        final result = ScoreUtil.scoreDays(scores);

        expect(result.length, 2, reason: 'Should have 2 unique days');
        expect(result[today.formatIso()]?.change, 10, reason: 'Should exclude score with vkey=days');
      });

      test('highScores should return sorted list of highest scoring days', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'verse2', change: 15),
          createScore(date: today - 1, vkey: 'verse3', change: 30),
          createScore(date: today - 2, vkey: 'verse4', change: 5),
        ];

        final result = ScoreUtil.highScores(scores);

        expect(result.length, 3, reason: 'Should return all unique days');
        expect(result[0].date, today - 1, reason: 'First item should be highest score day');
        expect(result[0].change, 30, reason: 'First item should have highest score');
        expect(result[1].date, today, reason: 'Second item should be second highest score day');
        expect(result[1].change, 25, reason: 'Second item should have combined score');
      });
    });

    // Group for all streak calculation tests
    group('getStreak', () {
      group('edge cases', () {
        test('should return null when scores list is empty', () {
          final result = ScoreUtil.getStreak((scores: [], today: testToday));
          expect(result, isNull, reason: 'Empty scores list should result in null streak');
        });

        test('should return null when latest date is not yesterday or today', () {
          // Setup a date that's more than 1 day before "today"
          final tooOldDate = testToday - 2;
          final scores = [
            createScore(date: tooOldDate, vkey: 'v1'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));
          expect(result, isNull, reason: 'Outdated scores should result in null streak');
        });

        test('should work with today only', () {
          final scores = [
            createScore(date: testToday, vkey: 'v1'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull, reason: 'Should calculate streak with just today');
          expect(result?.change, 1, reason: 'Streak should be 1 day with just today');
          expect(result?.date, testToday, reason: 'Streak date should be today');
          expect(result?.vkey, 'days', reason: 'Streak vkey should be days');
        });

        test('should work with yesterday and today', () {
          final scores = [
            createScore(date: testToday - 1, vkey: 'v1'),
            createScore(date: testToday, vkey: 'v2'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull, reason: 'Should calculate streak with yesterday and today');
          expect(result?.change, 2, reason: 'Streak should be 2 days with yesterday and today');
        });
      });

      group('streak calculation', () {
        test('should count consecutive days correctly', () {
          // Create scores for 3 consecutive days (today, yesterday, and 2 days ago)
          final scores = [
            createScore(date: testToday - 2, vkey: 'v1'),
            createScore(date: testToday - 1, vkey: 'v2'),
            createScore(date: testToday, vkey: 'v3'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull);
          expect(result?.vkey, 'days');
          expect(result?.date, testToday);
          expect(result?.change, 3, reason: 'Should count all 3 consecutive days');
        });

        test('should handle non-consecutive days', () {
          // Create scores with a gap in the sequence
          final scores = [
            createScore(date: testToday - 3, vkey: 'v1'),
            // Gap here at testToday - 2
            createScore(date: testToday - 1, vkey: 'v2'),
            createScore(date: testToday, vkey: 'v3'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull);
          expect(result?.change, 2, reason: 'Should only count last 2 consecutive days');
        });

        test('should handle merged streaks with days key', () {
          // Create scores with a merged streak
          final scores = [
            // An older merged streak of 5 days
            createScore(date: testToday - 2, vkey: 'days', change: 5),
            // Recent activities continuing the streak
            createScore(date: testToday - 1, vkey: 'v1'),
            createScore(date: testToday, vkey: 'v2'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull);
          expect(result?.vkey, 'days');
          expect(result?.date, testToday);
          expect(result?.change, 7, reason: '5 from merged streak + 2 recent days = 7');
        });
      });

      group('special cases', () {
        late List<ScoreEntity> multipleScoresPerDay;
        late List<ScoreEntity> brokenStreakScores;
        late List<ScoreEntity> deletedScoresTest;
        final accountId = 123;

        setUp(() {
          // Create test data for multiple scores per day test - sorted by date (oldest first)
          multipleScoresPerDay = [
            createScore(date: testToday - 3, vkey: 'verse5', change: 25, accountId: accountId),
            createScore(date: testToday - 3, vkey: 'verse6', change: 5, accountId: accountId),
            createScore(date: testToday - 2, vkey: 'verse4', change: 30, accountId: accountId),
            createScore(date: testToday - 1, vkey: 'verse1', change: 5, accountId: accountId),
            createScore(date: testToday - 1, vkey: 'verse3', change: 20, accountId: accountId),
            createScore(date: testToday, vkey: 'verse1', change: 10, accountId: accountId),
            createScore(date: testToday, vkey: 'verse2', change: 15, accountId: accountId),
          ];

          // Create test data for broken streak test - sorted by date (oldest first)
          brokenStreakScores = [
            createScore(date: testToday - 3, vkey: 'verse4', change: 5, accountId: accountId),
            createScore(date: testToday - 3, vkey: 'verse5', change: 10, accountId: accountId),
            // Gap at testToday - 2
            createScore(date: testToday - 1, vkey: 'verse3', change: 20, accountId: accountId),
            createScore(date: testToday, vkey: 'verse1', change: 10, accountId: accountId),
            createScore(date: testToday, vkey: 'verse2', change: 15, accountId: accountId),
          ];

          // Create test data for deleted scores test - sorted by date (oldest first)
          deletedScoresTest = [
            createScore(date: testToday - 3, vkey: 'verse6', change: 25, accountId: accountId),
            createScore(date: testToday - 2, vkey: 'verse5', change: 30, accountId: accountId, deleted: true),
            createScore(date: testToday - 1, vkey: 'verse3', change: 20, accountId: accountId),
            createScore(date: testToday - 1, vkey: 'verse4', change: 5, accountId: accountId),
            createScore(date: testToday, vkey: 'verse1', change: 10, accountId: accountId),
            createScore(date: testToday, vkey: 'verse2', change: 15, accountId: accountId, deleted: true),
          ];
        });

        test('should handle multiple scores per day correctly', () {
          final streak = ScoreUtil.getStreak((scores: multipleScoresPerDay, today: testToday));

          expect(streak, isNotNull, reason: 'Streak should not be null with consecutive days');
          expect(streak!.change, 4, reason: 'Should count 4 unique days, not individual scores');
          expect(streak.vkey, 'days');
          expect(streak.date, testToday);

          // Additional validation using scoreDays to confirm day aggregation
          final scoreDays = ScoreUtil.scoreDays(multipleScoresPerDay);
          expect(scoreDays.length, 4, reason: 'Should aggregate to 4 unique days');
          expect(scoreDays[testToday.formatIso()]?.change, 25, reason: 'Today scores should sum to 25');
          expect(scoreDays[(testToday - 1).formatIso()]?.change, 25, reason: 'Yesterday scores should sum to 25');
          expect(scoreDays[(testToday - 2).formatIso()]?.change, 30, reason: 'Day 3 score should be 30');
          expect(scoreDays[(testToday - 3).formatIso()]?.change, 30, reason: 'Day 4 scores should sum to 30');
        });

        test('should limit streak calculation when there is a gap in days', () {
          final streak = ScoreUtil.getStreak((scores: brokenStreakScores, today: testToday));

          expect(streak, isNotNull, reason: 'Streak should not be null even with a gap');
          expect(streak!.change, 2, reason: 'Should only count days after the gap');
          expect(streak.vkey, 'days');
          expect(streak.date, testToday);
        });

        test('should exclude deleted scores from streak calculation', () {
          final streak = ScoreUtil.getStreak((scores: deletedScoresTest, today: testToday));

          expect(streak, isNotNull, reason: 'Streak should not be null with non-deleted scores');
          expect(streak!.change, 2, reason: 'Days with only deleted scores should not count');
          expect(streak.vkey, 'days');
          expect(streak.date, testToday);
        });
      });
    });

    group('utility functions', () {
      test('obsoleteScoreKeys should identify scores older than 4 months', () {
        final today = testToday;
        final oldDate = today - 121; // More than 120 days old (limit is 120)
        final recentDate = today - 30; // Less than 120 days old

        // Create test data with old scores and high scores
        final scores = [
          // Old scores that should be obsolete (not high scores)
          createScore(date: oldDate, vkey: 'old1', change: 10),
          createScore(date: oldDate, vkey: 'old2', change: 15),

          // Recent scores with high values (7 high scores)
          ...generateHighScores(
            startDate: recentDate,
            count: 7,
            baseScore: 100,
            scoreDecrement: 5,
          ),

          // Additional regular scores
          createScore(date: recentDate - 10, vkey: 'regular1', change: 20),
          createScore(date: recentDate - 15, vkey: 'regular2', change: 15),
        ];

        final result = ScoreUtil.obsoleteScoreKeys((allScores: scores, today: today));

        expect(result.length, 2, reason: 'Should identify 2 obsolete scores');
        expect(result.contains(scores[0].id.toString()), isTrue, reason: 'Should include first old score');
        expect(result.contains(scores[1].id.toString()), isTrue, reason: 'Should include second old score');
      });

      test('obsoleteScoreKeys should preserve high score days even when old', () {
        final today = testToday;
        final oldDate = today - 121; // More than 120 days old

        final scores = [
          // 7 old high scores that should be preserved (all on different days)
          ...generateHighScores(
            startDate: oldDate,
            count: 7,
            baseScore: 100,
            scoreDecrement: 5,
            keyPrefix: 'highscore',
          ),

          // Old score on a different day with lower value (should be obsolete)
          createScore(date: oldDate - 10, vkey: 'old', change: 5),

          // Recent regular score
          createScore(date: today - 5, vkey: 'recent', change: 20),
        ];

        final result = ScoreUtil.obsoleteScoreKeys((allScores: scores, today: today));

        expect(result.length, 1, reason: 'Should only mark the low-value old score as obsolete');
        expect(result.contains(scores[7].id.toString()), isTrue, reason: 'Should include the non-high score old entry');
        // Verify that none of the high scores are considered obsolete
        for (int i = 0; i < 7; i++) {
          expect(result.contains(scores[i].id.toString()), isFalse,
                reason: 'Should preserve old high score ${i+1}');
        }
      });
    });
  });
}
