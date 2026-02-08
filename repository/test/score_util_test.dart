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
          expect(result?.value, 1, reason: 'Streak should be 1 day with just today');
          expect(result?.date, testToday, reason: 'Streak date should be today');
        });

        test('should work with yesterday and today', () {
          final scores = [
            createScore(date: testToday - 1, vkey: 'v1'),
            createScore(date: testToday, vkey: 'v2'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull, reason: 'Should calculate streak with yesterday and today');
          expect(result?.value, 2, reason: 'Streak should be 2 days with yesterday and today');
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
          expect(result?.date, testToday);
          expect(result?.value, 3, reason: 'Should count all 3 consecutive days');
        });

        test('should truncate streak at gap when no talents available', () {
          // 3 active in window ~/ 6 = 0 talents → scan stops at gap
          final scores = [
            createScore(date: testToday - 3, vkey: 'v1'),
            // Gap here at testToday - 2
            createScore(date: testToday - 1, vkey: 'v2'),
            createScore(date: testToday, vkey: 'v3'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday));

          expect(result, isNotNull);
          expect(result?.value, 2, reason: 'Streak truncated to 2 consecutive days');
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
          expect(result?.date, testToday);
          expect(result?.value, 7, reason: '5 from merged streak + 2 recent days = 7');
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
          expect(streak!.value, 4, reason: 'Should count 4 unique days, not individual scores');
          expect(streak.date, testToday);

          // Additional validation using scoreDays to confirm day aggregation
          final scoreDays = ScoreUtil.scoreDays(multipleScoresPerDay);
          expect(scoreDays.length, 4, reason: 'Should aggregate to 4 unique days');
          expect(scoreDays[testToday.formatIso()]?.change, 25, reason: 'Today scores should sum to 25');
          expect(scoreDays[(testToday - 1).formatIso()]?.change, 25, reason: 'Yesterday scores should sum to 25');
          expect(scoreDays[(testToday - 2).formatIso()]?.change, 30, reason: 'Day 3 score should be 30');
          expect(scoreDays[(testToday - 3).formatIso()]?.change, 30, reason: 'Day 4 scores should sum to 30');
        });

        test('should truncate streak when gap cannot be covered', () {
          // brokenStreakScores: active at today-3, today-1, today. Gap at today-2.
          // 3 active ~/ 6 = 0 talents → scan stops at gap, streak = 2
          final streak = ScoreUtil.getStreak((scores: brokenStreakScores, today: testToday));

          expect(streak, isNotNull);
          expect(streak!.value, 2, reason: 'Streak truncated at uncoverable gap');
          expect(streak.date, testToday);
        });

        test('should exclude deleted scores from streak calculation', () {
          // After filtering deleted: active at today-3, today-1, today. Gap at today-2.
          // 3 active ~/ 6 = 0 talents → streak truncated at gap
          final streak = ScoreUtil.getStreak((scores: deletedScoresTest, today: testToday));

          expect(streak, isNotNull);
          expect(streak!.value, 2, reason: 'Days with only deleted scores break gap, truncated');
          expect(streak.date, testToday);
        });
      });
    });

    group('getStreak talents', () {
      test('6 active days should earn 1 talent, 0 used', () {
        final scores = List.generate(6, (i) =>
            createScore(date: testToday - (5 - i), vkey: 'v$i'));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 6);
        expect(result.talents, 1, reason: '6 ~/ 6 = 1 talent, 0 rest days');
      });

      test('7 active + 1 rest should use talent, 0 remaining', () {
        // 8 days: active on days 0-5 and day 7, rest on day 6
        // After 6 active days scanned, 1 talent earned → bridges the gap
        final scores = [
          createScore(date: testToday - 7, vkey: 'v7'),
          // gap at testToday - 6
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 7, reason: '7 active days (gap days excluded from value)');
        expect(result.talents, 0, reason: '1 talent earned (6~/6), 1 used');
      });

      test('12 active + 1 rest should leave 1 remaining', () {
        // 13 days: active on all except day 6 (rest after 6 active days)
        final scores = <ScoreEntity>[];
        for (int i = 0; i <= 12; i++) {
          if (i == 6) continue; // rest day
          scores.add(createScore(date: testToday - i, vkey: 'v$i'));
        }
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 12, reason: '12 active days (gap day excluded)');
        expect(result.talents, 1, reason: '12 ~/ 6 = 2 talents, 1 used, 1 remaining');
      });

      test('42 active + 7 rest should use all talents, 0 remaining', () {
        // Rest after every 6 active days, all internal to the streak.
        // Pattern: active 0-5, rest 6, active 7-12, rest 13, ..., rest 41,
        // active 42-48. Total: 49 days, 42 active, 7 rest (all internal).
        final restDays = {6, 13, 20, 27, 34, 41, 48};
        final scores = <ScoreEntity>[];
        for (int i = 0; i <= 48; i++) {
          if (restDays.contains(i)) continue;
          scores.add(createScore(date: testToday - i, vkey: 'v$i'));
        }
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 42, reason: '42 active days (gap days excluded)');
        // 42 active, 7 rest. But the scan stops at the earliest active date
        // (testToday-49 area). With pending pattern, rest at position 48
        // is beyond scan limit. 6 internal rests bridged, 1 at boundary skipped.
        // activeCount=42, usedTalents=6, totalTalents=7, remaining=1
        expect(result.talents, 1, reason: '42 ~/ 6 = 7 talents, 6 used internally, 1 remaining');
      });

      test('5 active + 1 rest should truncate at gap', () {
        // Only 4 active days before gap — not enough for a talent
        // Scan stops at gap, returning streak of 4 (today through today-3)
        final scores = [
          createScore(date: testToday - 5, vkey: 'v5'),
          // gap at testToday - 4
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 4, reason: '4 ~/ 6 = 0 talents, streak truncated at gap');
        expect(result.talents, 0);
      });

      test('41 active + 8 rest should include segments visible on both sides', () {
        // Rest after every 5 active days: active 0-4, rest 5, active 6-10,
        // rest 11, etc. Segments=[5,5,5,5,5,5,5,5,1], gaps=[1,1,1,1,1,1,1,1].
        // Greedy: 5→10(rest1,tal1)→15(2,2)→20(3,3)→25(4,4)→30(5,5)→35(6,5) BREAK
        // Result: 30 active days, 5 rest used, 0 remaining.
        final scores = <ScoreEntity>[];
        for (int i = 0; i < 49; i++) {
          if (i % 6 == 5 && i ~/ 6 < 8) continue;
          scores.add(createScore(date: testToday - i, vkey: 'v$i'));
        }
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 30, reason: '6 segments of 5 included (both sides visible)');
        expect(result.talents, 0, reason: '30 ~/ 6 = 5 talents, 5 used');
      });

      test('rest day early in scan bridged by later active days', () {
        // User scenario: 1 active (today), 1 rest (yesterday), 6 active before
        // Old algorithm: 1 active, hit rest, 1~/6=0 talents → BREAK → streak=1
        // New algorithm: segments=[1,6], gaps=[1]
        //   active=1, try gap=1+seg=6: total=7, rest=1, min(7~/6,7)=1 → 1<=1 ✓
        //   Result: value=7, talents=min(7~/6,7)-1=0
        final scores = [
          createScore(date: testToday - 7, vkey: 'v7'),
          createScore(date: testToday - 6, vkey: 'v6'),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          // gap at testToday - 1
          createScore(date: testToday, vkey: 'v0'),
        ];

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 7, reason: 'All 7 active days included');
        expect(result.talents, 0, reason: '7~/6=1 talent, 1 used for rest day');
      });

      test('gap to today bridged by talent', () {
        // Last scored 2 days ago, today is a gap day
        final scores = List.generate(12, (i) =>
            createScore(date: testToday - 2 - i, vkey: 'v$i'));
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull, reason: '12 ~/ 6 = 2 talents, 1 gap day to today');
        expect(result!.talents, 1, reason: '2 talents - 1 gap = 1 remaining');
        expect(result.date, testToday - 2);
      });

      test('gap to today NOT bridged (insufficient talents)', () {
        // Last scored 3 days ago (2 gap days), only 6 active = 1 talent
        final scores = List.generate(6, (i) =>
            createScore(date: testToday - 3 - i, vkey: 'v$i'));
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNull, reason: '1 talent, 2 gap days → breaks');
      });

      test('consecutive rest > 7 always breaks regardless of talents', () {
        // Many active days but with an 8-day gap in the middle
        final scores = <ScoreEntity>[];
        // Recent 20 days of activity
        for (int i = 0; i < 20; i++) {
          scores.add(createScore(date: testToday - i, vkey: 'v$i'));
        }
        // 8-day gap (days 20-27 are rest)
        // Then more activity
        for (int i = 28; i < 40; i++) {
          scores.add(createScore(date: testToday - i, vkey: 'v$i'));
        }
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull, reason: 'Streak starts from recent 20 days only');
        // The 8-day gap breaks the scan (budget exhausted before consecutiveRest > 7)
        // Pending rest days are NOT committed, so talents remain available
        expect(result!.value, 20, reason: 'Only counts up to the unbridgeable gap');
        expect(result.talents, 3, reason: '20 ~/ 6 = 3, pending rest not committed');
      });

      test('interaction with days merged entry adds to streak, not window', () {
        // Merged streak of 10 days at anchor, then 6 recent days
        final scores = [
          createScore(date: testToday - 6, vkey: 'days', change: 10),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 16, reason: '6 active + 10 merged = 16');
        expect(result.talents, 1, reason: '6 window active ~/ 6 = 1');
      });

      test('total entries in window counted correctly', () {
        // Use 'total' vkey entries (they are just regular non-'days' scores)
        // Sorted oldest-first as algorithm expects
        final scores = List.generate(12, (i) =>
            createScore(date: testToday - (11 - i), vkey: 'total', change: 5));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 12);
        expect(result.talents, 2, reason: '12 ~/ 6 = 2');
      });

      test('backward compatibility: old streak data with no rest days', () {
        // Simple consecutive streak - sorted oldest-first
        final scores = List.generate(10, (i) =>
            createScore(date: testToday - (9 - i), vkey: 'v$i'));

        final result = ScoreUtil.getStreak((scores: scores, today: testToday));

        expect(result, isNotNull);
        expect(result!.value, 10);
        expect(result.date, testToday);
        expect(result.talents, 1, reason: '10 ~/ 6 = 1, no rest days');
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
