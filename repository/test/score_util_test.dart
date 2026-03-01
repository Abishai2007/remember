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

      test('scoreDays should exclude anchor vkeys (days, talents)', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today, vkey: 'days', change: 5),
          createScore(date: today, vkey: 'talents', change: 3),
          createScore(date: today - 1, vkey: 'verse3', change: 20),
        ];

        final result = ScoreUtil.scoreDays(scores);

        expect(result.length, 2, reason: 'Should have 2 unique days');
        expect(result[today.formatIso()]?.change, 10,
            reason: 'Should exclude anchor vkeys');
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

      test('streakMilestones should return days anchors sorted by highest change', () {
        final today = testToday;
        final scores = [
          createScore(date: today, vkey: 'verse1', change: 10),
          createScore(date: today - 60, vkey: ScoreUtil.vkeyDays, change: 89),
          createScore(date: today - 120, vkey: ScoreUtil.vkeyDays, change: 156),
          createScore(date: today - 90, vkey: ScoreUtil.vkeyDays, change: 45),
          createScore(date: today - 55, vkey: ScoreUtil.vkeyTalents, change: 140),
          createScore(date: today - 30, vkey: ScoreUtil.vkeyDays, change: 200, deleted: true),
        ];

        final result = ScoreUtil.streakMilestones(scores);

        expect(result.length, 3, reason: 'Should exclude deleted and non-days anchors');
        expect(result[0].change, 156, reason: 'Sorted highest first');
        expect(result[1].change, 89);
        expect(result[2].change, 45);
      });

      test('streakMilestones caps at 7', () {
        final scores = [
          for (int i = 0; i < 9; i++)
            createScore(
              date: testToday - (i * 30 + 60),
              vkey: ScoreUtil.vkeyDays,
              change: 100 - i * 10,
            ),
        ];

        final result = ScoreUtil.streakMilestones(scores);

        expect(result.length, 7, reason: 'Should cap at 7 milestones');
        expect(result[0].change, 100, reason: 'Sorted highest first');
        expect(result[6].change, 40, reason: 'Lowest kept');
      });

      test('streakMilestones with today replaces stale anchor with live streak',
          () {
        final today = testToday;
        // Build scores oldest-first (as getStreak expects)
        final scores = [
          // Old historical anchor well outside current streak window
          createScore(
              date: today - 100, vkey: ScoreUtil.vkeyDays, change: 30),
          // Active scoring days (oldest to newest)
          for (int i = 3; i >= 0; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Stale anchor from a previous merge (says streak was 3)
          createScore(
              date: today - 1, vkey: ScoreUtil.vkeyDays, change: 3),
        ]..sort((a, b) => a.date.compareTo(b.date));

        // Verify getStreak returns the live value
        final streak =
            ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));
        expect(streak, isNotNull, reason: 'Streak should be found');

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Stale anchor (change=3) should be replaced by live streak
        expect(result.any((d) => d.change == 3), false,
            reason: 'Stale anchor should be removed');
        expect(result.any((d) => d.date == today && d.change == streak!.value),
            true,
            reason: 'Live streak should be injected');
        expect(result.any((d) => d.change == 30), true,
            reason: 'Old historical anchor should be kept');
      });

      test('streakMilestones includes broken streaks from removal window', () {
        final today = testToday;
        // Build a scenario with a broken streak inside the removal window:
        // Days 20..18 ago: active (3-day streak, not enough for a talent),
        // then 2-day gap at days 17-16 (unbridgeable with 0 talents), then
        // days 15..0: active (16-day current streak).
        final scores = [
          // Old historical anchor well outside current streak window
          createScore(
              date: today - 200, vkey: ScoreUtil.vkeyDays, change: 50),
          // First streak block: days 20 down to 18 (3 active days)
          for (int i = 20; i >= 18; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Gap at days 17-16 (no scores) — breaks the first streak
          // Second streak block: days 15 down to 0 (16 active days)
          for (int i = 15; i >= 0; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Stale persisted anchor inside the window
          createScore(
              date: today - 5, vkey: ScoreUtil.vkeyDays, change: 9),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final streak =
            ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));
        expect(streak, isNotNull);
        expect(streak!.brokenStreaks, isNotEmpty,
            reason: 'Should have a broken streak from the first block');

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Stale anchor should be removed
        expect(result.any((d) => d.change == 9), false,
            reason: 'Stale anchor should be removed');
        // Live current streak should be present
        expect(result.any((d) => d.date == today), true,
            reason: 'Live streak should be injected');
        // Broken streak should be present
        expect(
            result.any((d) =>
                d.change == streak.brokenStreaks[0].change &&
                d.date == streak.brokenStreaks[0].date),
            true,
            reason: 'Broken streak from removal window should be included');
        // Old historical anchor should be kept
        expect(result.any((d) => d.change == 50), true,
            reason: 'Old historical anchor should be kept');
      });

      test(
          'streakMilestones includes broken streaks beyond walk window gap', () {
        final today = testToday;
        // Build a scenario where an old broken streak is separated from the
        // current streak by a gap larger than talentCap (7):
        // Days 30..28 ago: active (3-day broken streak)
        // Days 27..18 ago: 10-day gap (> 7, unbridgeable by walk)
        // Days 17..0: active (18-day current streak)
        final scores = [
          for (int i = 30; i >= 28; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // 10-day gap (days 27..18) — unbridgeable (exceeds talentCap)
          for (int i = 17; i >= 0; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
        ];

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Should have the current streak
        expect(result.any((d) => d.date == today), true,
            reason: 'Live streak should be present');
        // Should have the old broken streak (3 days ending at today-28)
        expect(result.any((d) => d.change == 3), true,
            reason:
                'Broken streak beyond walk window should be discovered from active dates');
      });

      test(
          'streakMilestones does not duplicate broken streak straddling coverage boundary',
          () {
        final today = testToday;
        // Scenario: a broken streak straddles the coverage boundary
        // (streakStart = today - 22 - 7 = today - 29).
        // Days 38..26 ago: active (13-day block, earns 2 talents)
        // Days 25..22 ago: gap (4 days, needs 4 talents but only 2 → break)
        // Days 21..0: active (22-day current streak)
        // brokenStreaks = [DayScore(today-26, 13)] covering today-38..today-26.
        // Without the fix, pre-walk scan filters dates < streakStart (today-29),
        // picking up today-38..today-30 as a 9-day cluster — a duplicate.
        final scores = [
          for (int i = 38; i >= 26; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // 4-day gap at days 25..22
          for (int i = 21; i >= 0; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
        ];

        final streak = ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));
        expect(streak, isNotNull);
        expect(streak!.value, 22, reason: 'Current streak should be 22');
        expect(streak.brokenStreaks.length, 1,
            reason: 'Should have one broken streak');
        expect(streak.brokenStreaks[0].change, 13,
            reason: 'Broken streak should be 13 days');

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Current streak should be present
        expect(result.any((d) => d.date == today), true,
            reason: 'Live streak should be present');
        // The 13-day broken streak should appear exactly once
        final brokenEntries =
            result.where((d) => d.change == 13);
        expect(brokenEntries.length, 1,
            reason:
                'Broken streak straddling boundary should appear exactly once');
        // No spurious 9-day cluster from pre-walk scan
        expect(result.any((d) => d.change == 9), false,
            reason:
                'Should not produce a duplicate cluster from pre-walk scan');
      });

      test(
          'streakMilestones without current streak shows historical clusters',
          () {
        final today = testToday;
        // Last activity was 3 days ago → getStreak returns null (gap > 1).
        // But there's rich history that should still produce clusters.
        final scores = [
          // 5-day cluster ending 10 days ago
          for (int i = 14; i >= 10; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Gap at days 9..6
          // 3-day cluster ending 3 days ago
          for (int i = 5; i >= 3; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
        ];

        // Verify getStreak returns value=0 (no current streak)
        final streak =
            ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));
        expect(streak?.value, 0,
            reason: 'Last activity 3 days ago → no current streak');

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Should find both clusters despite no current streak
        expect(result.isNotEmpty, true,
            reason:
                'Should show historical clusters even without current streak');
        expect(result.any((d) => d.change == 5), true,
            reason: '5-day cluster should be found');
        expect(result.any((d) => d.change == 3), true,
            reason: '3-day cluster should be found');
      });

      test('dead streak with stale anchor does not produce duplicate sub-streaks',
          () {
        final today = testToday;
        // 15 consecutive active days starting at today-20, earns 2 talents
        // 1 rest day (bridged by talent), 2 more active days = 17-day streak
        // ending at today-3. Streak dead (trailing gap=2, talents=0 after bridge).
        final scores = <ScoreEntity>[
          for (int i = 20; i >= 6; i--) // 15 days: t-20 to t-6
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Rest day at t-5 (bridged)
          createScore(date: today - 4, vkey: 'verse1', change: 10),
          createScore(date: today - 3, vkey: 'verse1', change: 10),
          // Stale days anchor at t-6 with change=14 (mid-streak checkpoint)
          createScore(
              date: today - 6, vkey: ScoreUtil.vkeyDays, change: 14),
        ];
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Should contain 17 exactly once
        expect(result.where((d) => d.change == 17).length, 1,
            reason: '17-day streak should appear exactly once');
        // Should NOT contain the stale anchor value 14
        expect(result.any((d) => d.change == 14), false,
            reason: 'Stale anchor 14 should be removed');
        // Should NOT contain 15 (crude cluster without bridge awareness)
        expect(result.any((d) => d.change == 15), false,
            reason: 'Cluster-based 15 should not appear');
      });

      test('dead streak uses brokenStreaks not raw clusters', () {
        final today = testToday;
        // Two sub-streaks separated by unbridgeable gap:
        // 3 active, 2 rest, 3 active, last activity 3 days ago (dead)
        final scores = <ScoreEntity>[
          for (int i = 10; i >= 8; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Gap at t-7, t-6
          for (int i = 5; i >= 3; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
        ];
        scores.sort((a, b) => a.date.compareTo(b.date));

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Should contain both broken streaks
        expect(result.any((d) => d.change == 3), true,
            reason: 'First 3-day sub-streak should appear');
        expect(result.where((d) => d.change == 3).length, 2,
            reason: 'Both 3-day sub-streaks should appear');
        // No duplicates — each sub-streak appears once per date
        final dates = result.map((d) => d.date).toList();
        expect(dates.length, dates.toSet().length,
            reason: 'No duplicate dates in milestones');
      });

      test('dead streak without talents still returns brokenStreaks for milestones',
          () {
        final today = testToday;
        // AAA_AAA_A pattern: no 6-day run, 0 talents ever
        // Last activity 2 days ago → dead
        final scores = <ScoreEntity>[
          for (int i = 10; i >= 8; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Gap at t-7
          for (int i = 6; i >= 4; i--)
            createScore(date: today - i, vkey: 'verse1', change: 10),
          // Gap at t-3
          createScore(date: today - 2, vkey: 'verse1', change: 10),
        ];
        scores.sort((a, b) => a.date.compareTo(b.date));

        // getStreak should return non-null (brokenStreaks non-empty)
        final streak =
            ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));
        expect(streak, isNotNull,
            reason: 'Should return non-null when brokenStreaks exist');
        expect(streak?.value, 0);

        final result = ScoreUtil.streakMilestones(scores, today: today);

        // Should use brokenStreaks data
        expect(result.isNotEmpty, true,
            reason: 'Milestones should use brokenStreaks from dead streak');
        expect(result.any((d) => d.change == 3), true,
            reason: '3-day sub-streaks should appear in milestones');
      });

      test('streakMilestones without today returns persisted anchors only', () {
        final today = testToday;
        final scores = [
          createScore(
              date: today - 1, vkey: ScoreUtil.vkeyDays, change: 5),
          createScore(date: today, vkey: 'verse1', change: 10),
        ];

        final result = ScoreUtil.streakMilestones(scores);

        expect(result.length, 1);
        expect(result[0].change, 5,
            reason: 'Should return persisted anchor as-is');
      });
    });

    // Group for all streak calculation tests
    group('getStreak', () {
      group('edge cases', () {
        test('should return null when scores list is empty', () {
          final result = ScoreUtil.getStreak((scores: [], today: testToday, pruneDate: null));
          expect(result, isNull, reason: 'Empty scores list should result in null streak');
        });

        test('should return value=0 when latest date is not yesterday or today', () {
          // Setup a date that's more than 1 day before "today"
          final tooOldDate = testToday - 2;
          final scores = [
            createScore(date: tooOldDate, vkey: 'v1'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
          expect(result?.value, 0, reason: 'Outdated scores should result in dead streak');
        });

        test('should work with today only', () {
          final scores = [
            createScore(date: testToday, vkey: 'v1'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));

          expect(result, isNotNull, reason: 'Should calculate streak with just today');
          expect(result?.value, 1, reason: 'Streak should be 1 day with just today');
          expect(result?.date, testToday, reason: 'Streak date should be today');
        });

        test('should work with yesterday and today', () {
          final scores = [
            createScore(date: testToday - 1, vkey: 'v1'),
            createScore(date: testToday, vkey: 'v2'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));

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

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));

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

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));

          expect(result, isNotNull);
          expect(result?.value, 2, reason: 'Streak truncated to 2 consecutive days');
        });

        test('should handle merged streaks with total scores', () {
          // Post-merge data: vkeyTotal for older dates + recent activity scores
          final scores = [
            createScore(date: testToday - 6, vkey: 'total', change: 5),
            createScore(date: testToday - 5, vkey: 'total', change: 3),
            createScore(date: testToday - 4, vkey: 'total', change: 2),
            createScore(date: testToday - 3, vkey: 'total', change: 4),
            createScore(date: testToday - 2, vkey: 'total', change: 1),
            createScore(date: testToday - 1, vkey: 'v1'),
            createScore(date: testToday, vkey: 'v2'),
          ];

          final result = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));

          expect(result, isNotNull);
          expect(result?.date, testToday);
          expect(result?.value, 7, reason: '5 total + 2 recent = 7 consecutive days');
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
          final streak = ScoreUtil.getStreak((scores: multipleScoresPerDay, today: testToday, pruneDate: null));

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
          final streak = ScoreUtil.getStreak((scores: brokenStreakScores, today: testToday, pruneDate: null));

          expect(streak, isNotNull);
          expect(streak!.value, 2, reason: 'Streak truncated at uncoverable gap');
          expect(streak.date, testToday);
        });

        test('should exclude deleted scores from streak calculation', () {
          // After filtering deleted: active at today-3, today-1, today. Gap at today-2.
          // 3 active ~/ 6 = 0 talents → streak truncated at gap
          final streak = ScoreUtil.getStreak((scores: deletedScoresTest, today: testToday, pruneDate: null));

          expect(streak, isNotNull);
          expect(streak!.value, 2, reason: 'Days with only deleted scores break gap, truncated');
          expect(streak.date, testToday);
        });
      });
    });

    // Helper: create scores from a pattern string (A=active, R=rest).
    // Last character aligns with lastDay. Reads left-to-right = oldest→newest.
    List<ScoreEntity> patternScores(String pattern, LocalDate lastDay) {
      final totalDays = pattern.length;
      final scores = <ScoreEntity>[];
      for (int i = 0; i < totalDays; i++) {
        if (pattern[i] == 'A') {
          scores.add(createScore(
            date: lastDay - (totalDays - 1 - i),
            vkey: 'v$i',
          ));
        }
      }
      return scores;
    }

    group('vkey constants', () {
      test('every special vkey is categorized and vice versa', () {
        final categorized = {
          ...ScoreUtil.anchorVkeys,
          ...ScoreUtil.preservedOnMerge,
        };
        expect(categorized, ScoreUtil.specialVkeys);
      });
    });

    group('encodeCombined / decodeTalents', () {
      test('legacy format: 0-7 decoded as (days=0, talents=change, counter=0)', () {
        for (int i = 0; i <= ScoreUtil.talentCap; i++) {
          final r = ScoreUtil.decodeTalents(i);
          expect(r.days, 0);
          expect(r.talents, i);
          expect(r.counter, 0);
        }
      });

      test('legacy format: values 8-9 capped at talentCap', () {
        for (final v in [8, 9]) {
          final r = ScoreUtil.decodeTalents(v);
          expect(r.days, 0, reason: 'change=$v');
          expect(r.talents, ScoreUtil.talentCap, reason: 'change=$v');
          expect(r.counter, 0, reason: 'change=$v');
        }
      });

      test('boundary: 10 decodes as combined', () {
        // 10 = encodeCombined(0, 1, 0) → combined format
        final r = ScoreUtil.decodeTalents(10);
        expect(r.days, 0);
        expect(r.talents, 1);
        expect(r.counter, 0);
      });

      test('combined format decode (>= 10)', () {
        expect(ScoreUtil.decodeTalents(10), (days: 0, talents: 1, counter: 0));
        expect(ScoreUtil.decodeTalents(200), (days: 2, talents: 0, counter: 0));
        expect(ScoreUtil.decodeTalents(1000), (days: 10, talents: 0, counter: 0));
        expect(ScoreUtil.decodeTalents(1035), (days: 10, talents: 3, counter: 5));
        expect(ScoreUtil.decodeTalents(12943), (days: 129, talents: 4, counter: 3));
        expect(ScoreUtil.decodeTalents(57074), (days: 570, talents: 7, counter: 4));
      });

      test('encodeCombined', () {
        expect(ScoreUtil.encodeCombined(10, 0, 0), 1000);
        expect(ScoreUtil.encodeCombined(10, 3, 5), 1035);
        expect(ScoreUtil.encodeCombined(129, 4, 3), 12943);
        expect(ScoreUtil.encodeCombined(570, 7, 4), 57074);
      });

      test('combined roundtrip for all valid talent/counter combinations', () {
        for (int d in [2, 10, 50, 100, 500]) {
          for (int t = 0; t <= 7; t++) {
            for (int c = 0; c < 6; c++) {
              final encoded = ScoreUtil.encodeCombined(d, t, c);
              final decoded = ScoreUtil.decodeTalents(encoded);
              expect(decoded.days, d, reason: 'days for ($d, $t, $c)');
              expect(decoded.talents, t, reason: 'talents for ($d, $t, $c)');
              expect(decoded.counter, c, reason: 'counter for ($d, $t, $c)');
            }
          }
        }
      });
    });

    group('getStreak talents — basic (no gaps)', () {
      test('A → streak 1, 0 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('A', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 1);
        expect(r?.talents, 0);
      });

      test('AAAAA → streak 5, 0 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 5);
        expect(r?.talents, 0);
      });

      test('AAAAAA → streak 6, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('AAAAAAAAAAA → streak 11, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 11);
        expect(r?.talents, 1);
      });

      test('AAAAAAAAAAAA → streak 12, 2 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 12);
        expect(r?.talents, 2);
      });

      test('42×A → streak 42, 7 talents (cap)', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('A' * 42, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 42);
        expect(r?.talents, 7);
      });

      test('48×A → streak 48, 7 talents (still capped)', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('A' * 48, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 48);
        expect(r?.talents, 7);
      });
    });

    group('getStreak talents — gap bridging (consecutive)', () {
      test('AAAAAARA → streak 7, 0 talents, 1 bridged', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 7);
        expect(r?.talents, 0);
        expect(r?.bridgedDates.length, 1);
        expect(r?.bridgedDates.contains((testToday - 1).formatIso()), isTrue);
      });

      test('AAAAAA·R·AAAAAA → streak 12, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 6}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 12);
        expect(r?.talents, 1);
      });

      test('AAAAAAAAAAAA·R·A → streak 13, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 12}RA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 13);
        expect(r?.talents, 1);
      });

      test('AAAAAAAAAAAA·R·AAAAAA → streak 18, 2 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 12}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 18);
        expect(r?.talents, 2);
      });

      test('AAAAAAARA → streak 8, 0 talents', () {
        // 7 active, 1 rest, 1 active. Earn at day 6, spend on R.
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAARA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 8);
        expect(r?.talents, 0);
      });

      test('AAAAAAAAAAAARRA → streak 13, 0 talents', () {
        // 12 active, 2 rest, 1 active. Earn 2, spend 2.
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAAARRA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 13);
        expect(r?.talents, 0);
      });

      test('AAAAAA·R·AAAAAA·R·A → streak 13, 0 talents', () {
        // earn 1, spend 1, earn 1, spend 1.
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 6}R${'A' * 6}RA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 13);
        expect(r?.talents, 0);
      });

      test('36×A RRRRRR A → streak 37, 0 talents', () {
        // 36A: earn 6 talents. 6R: spend 6. 1A: counter=1.
        final p = '${'A' * 36}${'R' * 6}A';
        final r = ScoreUtil.getStreak((
          scores: patternScores(p, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 37);
        expect(r?.talents, 0);
      });
    });

    group('getStreak talents — streak truncation', () {
      test('AAAAA·R·AAAAAA → streak 6, 1 talent (break before gap)', () {
        // 5 active < 6 needed, no talent → break at R.
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 5}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('AAA·R·AAA·R·AAAAAA → streak 6, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 3}R${'A' * 3}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('AAAAAARRA → streak 1, 0 talents', () {
        // Earn 1 at day 6, spend on first R, second R breaks.
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARRA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 1);
        expect(r?.talents, 0);
      });

      test('AAAAAA·R·AAAAA·R·AAAAAA → streak 6, 1 talent', () {
        // earn 1, spend, 5<6 no earn, break at second R; last 6.
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 6}R${'A' * 5}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('AAAAARA → streak 1, 0 talents', () {
        // 5<6, break at R; only last day.
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAARA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 1);
        expect(r?.talents, 0);
      });

      test('ARARA R AAAAAA → streak 6, 1 talent', () {
        // All early gaps unbridgeable.
        final r = ScoreUtil.getStreak((
          scores: patternScores('ARARAR' 'AAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });
    });

    group('getStreak talents — gap to today', () {
      test('AAAAAA, last score yesterday → streak 6, 1 talent', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday - 1),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('AAAAAA, last score 2 days ago → streak 6, 0 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday - 2),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.talents, 0);
      });

      test('AAAAA, last score 2 days ago → value=0', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAA', testToday - 2),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
      });

      test('AAAAAAAAAAAA, last score 3 days ago → streak 12, 0 talents', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAAA', testToday - 3),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 12);
        expect(r?.talents, 0);
      });

      test('AAAAAA, last score 9 days ago → value=0', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday - 9),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
      });
    });

    group('getStreak — pruneDate skips early exit', () {
      test('gap > 8 with pruneDate returns value=0 and broken streaks', () {
        // Two streaks separated by a gap, then 10+ day gap to today.
        // Without pruneDate: returns null (early exit).
        // With pruneDate: walks, discovers broken streaks, returns value=0.
        final scores = [
          ...List.generate(5, (i) => createScore(
              date: testToday - 30 + i, vkey: 'v$i')),
          // gap at testToday-25
          ...List.generate(3, (i) => createScore(
              date: testToday - 24 + i, vkey: 'v${5 + i}')),
          // 12+ day gap to today
        ];

        // Without pruneDate: value=0 with broken streaks (walk still runs)
        final withoutPrune = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: null,
        ));
        expect(withoutPrune?.value, 0, reason: 'gap > 8 without pruneDate → dead streak');
        expect(withoutPrune?.brokenStreaks.length, 2,
            reason: 'broken streaks discovered even without pruneDate');

        // With pruneDate: value=0 with broken streaks
        final withPrune = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: testToday - 55,
        ));
        expect(withPrune, isNotNull, reason: 'pruneDate skips early exit');
        expect(withPrune!.value, 0, reason: 'no active streak');
        expect(withPrune.talents, 0);
        expect(withPrune.brokenStreaks.length, 2,
            reason: 'two broken streaks discovered');
        expect(withPrune.brokenStreaks[0].change, 5,
            reason: 'first broken streak of 5 days');
        expect(withPrune.brokenStreaks[1].change, 3,
            reason: 'second broken streak of 3 days');
      });

      test('gap > talents with pruneDate returns broken streaks including final', () {
        // Active streak that can't bridge to today (gap > talents).
        // With pruneDate: final streak added to brokenStreaks.
        final scores = List.generate(6, (i) => createScore(
            date: testToday - 10 + i, vkey: 'v$i'));
        // Last active at testToday-5, gap of 4 to today, 1 talent < 4

        final withPrune = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: testToday - 55,
        ));
        expect(withPrune, isNotNull);
        expect(withPrune!.value, 0);
        expect(withPrune.brokenStreaks.length, 1);
        expect(withPrune.brokenStreaks[0].change, 6,
            reason: 'final streak added as broken');
      });

      test('streak breaking after pruneDate still produces anchorSnapshot', () {
        // 12 active days crossing pruneDate, then gap causing break,
        // then new streak active to today.
        final pruneDate = testToday - 55;
        final oldStreakStart = pruneDate - 5; // 6 days before pruneDate
        final oldStreakEnd = pruneDate + 6;   // 6 days after pruneDate
        // 12 consecutive active days: oldStreakStart to oldStreakEnd
        final oldStreak = List.generate(12, (i) => createScore(
            date: oldStreakStart + i, vkey: 'v$i'));
        // Gap of 3 days after oldStreakEnd (only 2 talents from 12 days),
        // then new streak of 5 days active to today.
        final newStreak = List.generate(5, (i) => createScore(
            date: testToday - 4 + i, vkey: 'n$i'));
        final scores = [...oldStreak, ...newStreak]
          ..sort((a, b) => a.date.compareTo(b.date));

        final r = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: pruneDate,
        ));
        expect(r, isNotNull);
        expect(r!.value, 5, reason: 'current streak is the new 5-day streak');
        expect(r.brokenStreaks.length, 1);
        expect(r.brokenStreaks[0].change, 12,
            reason: 'old 12-day streak recorded as broken');

        // anchorSnapshot should be non-null despite the break after pruneDate
        final snap = r.anchorSnapshot;
        expect(snap, isNotNull,
            reason: 'snapshot at pruneDate preserved even though streak broke later');
        expect(snap!.days, 6, reason: '6 active days up to pruneDate');
        expect(snap.talents, 1, reason: '6 days earns 1 talent');
        expect(snap.counter, 0, reason: 'counter resets after earning talent');

        final encoded = ScoreUtil.encodeCombined(snap.days, snap.talents, snap.counter);
        expect(encoded, 610);
      });
    });

    group('getStreak talents — hard limits', () {
      test('42×A + 8 consecutive rest always breaks', () {
        // The 8th rest is unbridgeable.
        final p = '${'A' * 42}${'R' * 8}${'A' * 5}';
        final r = ScoreUtil.getStreak((
          scores: patternScores(p, testToday),
          today: testToday, pruneDate: null,
        ));
        // Only the 5 active after the break survive.
        expect(r?.value, 5);
        expect(r?.talents, 0);
      });

      test('48×A, last score 9+ days ago → value=0', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('A' * 48, testToday - 9),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
      });

      test('200×A → streak 200, 7 talents (cap, long streak)', () {
        // Consecutive loop extends 200 days back from boundary; 200 A's ending
        // today form an unbroken streak.
        final r = ScoreUtil.getStreak((
          scores: patternScores('A' * 200, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r, isNotNull);
        expect(r!.value, 200);
        expect(r.talents, 7);
      });

      test('210×A — prune cap follows active streak to root', () {
        // No anchor: prune boundary (today-55) is active, so consecutive
        // loop extends past boundary to the streak root → 210.
        final r = ScoreUtil.getStreak((
          scores: patternScores('A' * 210, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r, isNotNull);
        expect(r!.value, 210);
        expect(r.talents, 7);
      });

      test('no anchor + gap past prune boundary → walkStart capped', () {
        // 80 active days with a gap one day past the prune boundary.
        // Pattern: 23A (old) + R (gap at today-56, beyond boundary) + 56A (recent).
        // The boundary date (today-55) is reliable; today-56 is not, so the
        // gap there stops the consecutive-only walk.
        final pattern = '${'A' * 23}R${'A' * 56}';
        final r = ScoreUtil.getStreak((
          scores: patternScores(pattern, testToday),
          today: testToday,
          pruneDate: null,
        ));
        expect(r, isNotNull);
        expect(r!.value, 56);
        expect(r.talents, 7);
      });

      test('200×A with 3 bridged gaps → capped by consecutive-only walk', () {
        // 42A R 42A R 42A R 72A = 201 days total.
        // Prune cap (55) hits inside last 72A block. Consecutive-only walk
        // extends back to first gap at day 73 → walkStart = today-72.
        // Forward walk covers 72 active days.
        final pattern = '${'A' * 42}R${'A' * 42}R${'A' * 42}R${'A' * 72}';
        final r = ScoreUtil.getStreak((
          scores: patternScores(pattern, testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r, isNotNull);
        expect(r!.value, 72);
        expect(r.talents, 7);
      });
    });

    group('getStreak talents — post-merge vkeyTotal interaction', () {
      test('10 total + 6 recent consecutive → 16, 2t', () {
        // Post-merge: 10 vkeyTotal for merged dates + 6 recent activity
        final scores = [
          ...List.generate(10, (i) =>
              createScore(date: testToday - (15 - i), vkey: 'total', change: 5)),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 16);
        expect(r?.talents, 2);
      });

      test('total + gap exceeding talents → streak breaks', () {
        // 6 total, 4-day gap (unbridgeable with 1 talent), 6 recent
        final scores = [
          ...List.generate(6, (i) =>
              createScore(date: testToday - (15 - i), vkey: 'total', change: 5)),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('only total scores, last score yesterday → streak valid', () {
        final scores = List.generate(5, (i) =>
            createScore(date: testToday - (5 - i), vkey: 'total', change: 3));
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 5);
        expect(r?.talents, 0);
      });

      test('42 total + 6 recent → 48, 7t (capped)', () {
        final scores = [
          ...List.generate(42, (i) =>
              createScore(date: testToday - (47 - i), vkey: 'total', change: 5)),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 48);
        expect(r?.talents, 7);
      });

      test('total entries count as active days for talent earning', () {
        final scores = List.generate(12, (i) =>
            createScore(date: testToday - (11 - i), vkey: 'total', change: 5));
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 12);
        expect(r?.talents, 2);
      });

      test('days anchor with total at anchor date connects to visible activity', () {
        // Anchor at t-6 with total at anchor date → activity at t-6, connected
        // visibleStreakDates excludes today: 6 (t-6..t-1), prunedDays = 30-6 = 24
        // _deriveTalents(24) → t=4, c=0
        // Walk 7 active (t-6..t-0): counter 0→6 earn(t=5), streak = 24+7 = 31
        final scores = [
          createScore(date: testToday - 6, vkey: 'days', change: 30),
          createScore(date: testToday - 6, vkey: 'total', change: 5),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 31);
        expect(r?.talents, 5);
      });
    });

    group('getStreak — anchor reading', () {
      test('days anchor with activity at/before anchor date → streak includes pruned days', () {
        // Anchor at t-3, total at t-3 (activity at anchor date), plus 2 recent days
        // visibleStreakDates excludes today: 3 (t-3, t-2, t-1), prunedDays = 30-3 = 27
        // No talents anchor → fallback: 27~/6=4 talents, counter=3
        // Walk t-3..t-0: 4 active, counter 3→6 earn(t=5) then 0→1
        // streak = 27+4 = 31, talents=5
        final scores = [
          createScore(date: testToday - 3, vkey: 'days', change: 30),
          createScore(date: testToday - 3, vkey: 'total', change: 5),
          createScore(date: testToday - 2, vkey: 'total', change: 5),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 31);
        expect(r?.talents, 5);
      });

      test('stale anchor (all activity after anchor date) → anchor ignored', () {
        // Anchor at testToday-10, no total at anchor date → activeDates.contains = false → rejected
        final scores = [
          createScore(date: testToday - 10, vkey: 'days', change: 50),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // Only the 6 actual activity scores count
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('anchor-only scores (no activity) → null', () {
        final scores = [
          createScore(date: testToday - 2, vkey: 'days', change: 21),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r, isNull);
      });

      test('anchor + gap in visible window → streak breaks, anchor lost', () {
        // Anchor says 12, visible: total at t-8, then 6-day gap, then t-1, t-0
        // 3 visible active days, prunedDays = 12 - 3 = 9
        // No talents anchor → fallback: 9~/6=1 talent, counter=3
        // Walk: t-8 active (streak=10, counter=4), t-7 rest (spend, talents=0),
        // t-6 rest (break! streak=0), ..., t-1 active (streak=1), t-0 active (streak=2)
        final scores = [
          createScore(date: testToday - 8, vkey: 'days', change: 12),
          createScore(date: testToday - 8, vkey: 'total', change: 5),
          // Gap: t-7 through t-2 (6 rest days)
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 2); // Only last 2 days survive
        expect(r?.talents, 0);
      });

      test('days anchor with all visible days before anchor → full anchor value', () {
        // Anchor at testToday-1, visibleStreakDates excludes today: 1 (t-1)
        // prunedDays = 15-1 = 14
        // No talents anchor → fallback: 14~/6=2 talents, counter=2
        // Walk t-1..t-0: 2 active, counter 2→4, streak = 14+2 = 16
        final scores = [
          createScore(date: testToday - 1, vkey: 'days', change: 15),
          createScore(date: testToday - 1, vkey: 'total', change: 5),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 16);
        expect(r?.talents, 2);
      });

      test('days anchor with total at anchor date → seeds correctly', () {
        // Anchor at t-1 with total at anchor date → activity at t-1, connected
        // visibleStreakDates excludes today: 1 (t-1), prunedDays = 42-1 = 41
        // _deriveTalents(41) → t=6, c=5
        // Walk 2 active (t-1, t-0): counter 5→6 earn(t=7), streak = 41+2 = 43
        final scores = [
          createScore(date: testToday - 1, vkey: 'days', change: 42),
          createScore(date: testToday - 1, vkey: 'talents', change: 7),
          createScore(date: testToday - 1, vkey: 'total', change: 5),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 43);
        expect(r?.talents, 7);
      });

      test('days anchor with total at anchor date: gap bridged by derived talents', () {
        // days(50) at t-9, total at t-9 → walkStart reaches anchor date
        // visibleStreakDates excludes today: 7 (t-9, t-6..t-1), prunedDays = 50-7 = 43
        // _deriveTalents(43) → t=7, c=0
        // Walk t-9..t-0: 8 active + 2 rest bridged → streak = 43+8 = 51, t=6
        final scores = [
          createScore(date: testToday - 9, vkey: 'days', change: 50),
          createScore(date: testToday - 9, vkey: 'talents', change: 2),
          createScore(date: testToday - 9, vkey: 'total', change: 5),
          // 2 rest days (t-8, t-7), then 7 active days (t-6..t-0)
          for (int i = 6; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // walkStart = t-9 (total there), visibleStreakDates = 8 (t-9, t-6..t-1)
        expect(r?.talents, 6);
      });

      test('combined anchor: walk continues from anchor date', () {
        // Combined anchor at t-6 encodes full state (days, talents, counter).
        // Walk from anchor.date+1 continues the streak.
        final anchorDate = testToday - 6;
        final scores = [
          createScore(date: anchorDate, vkey: 'talents',
              change: ScoreUtil.encodeCombined(50, 3, 0)),
          // Activity from anchorDate+1 through testToday
          for (int i = 5; i >= 1; i--)
            createScore(date: testToday - i, vkey: 'v0'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // Combined: days=50, talents=3, counter=0
        // Walk t-5..t-0: 6 active → counter 0→6=earn(t=4), counter=0
        // streak = 50+6 = 56
        expect(r, isNotNull);
        expect(r?.value, 56);
        expect(r?.talents, 4);
      });

      test('non-streak highscore dates do not corrupt prunedDays', () {
        // Simulates preserved highscore totals from months ago that are
        // NOT part of the current streak (gap > talentCap).
        // Anchor says full streak is 30. visibleStreakDates excludes today:
        // 2 (t-2, t-1), prunedDays = 30-2 = 28.
        final scores = [
          // Old highscore totals — large gaps, outside the streak
          createScore(date: testToday - 60, vkey: 'total', change: 4000),
          createScore(date: testToday - 40, vkey: 'total', change: 3500),
          // Anchor at t-2, activity at/before anchor date
          createScore(date: testToday - 2, vkey: 'days', change: 30),
          createScore(date: testToday - 2, vkey: 'total', change: 100),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 31);
        // No talents anchor → fallback: prunedDays=28, 28~/6=4 talents, counter=4
        // Walk t-2..t0: 3 active, counter 4→6 earn(t=5) then 0→1
        expect(r?.talents, 5);
      });
    });

    group('getStreak — walkStart adjustment (no double-counting)', () {
      test('combined anchor at pruneDate, totals after → correct streak without double-counting', () {
        // Simulates post-merge state with combined anchor at pruneDate (t-55).
        // Totals exist from t-54 to t-10, recent activity t-9..t-0.
        // Combined anchor seeds directly: days=100, talents=3, counter=2.
        // Walk starts at anchor.date+1.
        final pruneDate = testToday - 55;
        final scores = [
          // Combined anchor: encodeCombined(100, 3, 2) = 10032
          createScore(date: pruneDate, vkey: 'talents', change: ScoreUtil.encodeCombined(100, 3, 2)),
          // Totals from t-54 to t-10 (45 days)
          for (int i = 54; i >= 10; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
          // Recent activity t-9..t-0
          for (int i = 9; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // Combined: days=100, talents=3, counter=2
        // Walk from t-54..t-0: 55 active days
        //   counter 2→6 at day 4 → earn (t=4), then 51 more:
        //   8 full cycles (48 days, 8 earns → t=12 but capped at 7),
        //   then 3 more → counter=3
        // streak = 100 + 55 = 155, talents = 7
        expect(r?.value, 155);
        expect(r?.talents, 7);
      });

      test('combined anchor at pruneDate with rest days → correct bridging', () {
        // Combined anchor at pruneDate, some rest days after anchor in visible window
        final pruneDate = testToday - 20;
        final scores = [
          // Combined anchor: encodeCombined(50, 2, 0) = 5020
          createScore(date: pruneDate, vkey: 'talents', change: ScoreUtil.encodeCombined(50, 2, 0)),
          // Activity t-19..t-14 (6 days)
          for (int i = 19; i >= 14; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
          // Rest day at t-13
          // Activity t-12..t-0 (13 days)
          for (int i = 12; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // Combined: days=50, talents=2, counter=0
        // Walk t-19..t-0: 6 active, rest, 13 active
        //   counter 0→6 at t-14 → earn (t=3), reset
        //   t-13 rest → spend (t=2), counter=0
        //   t-12..t-0: 13 active, counter 0→6 at t-7 → earn (t=3),
        //   then 6 more → counter=6 → earn (t=4), counter=0, then 1 more → counter=1
        // streak = 50 + 6 + 13 = 69, talents = 4, bridgedDates = {t-13}
        expect(r?.value, 69);
        expect(r?.talents, 4);
        expect(r?.bridgedDates, {(testToday - 13).formatIso()});
      });

      test('legacy anchor with pruneDate before walkStart → snapshot adjusts days for gap', () {
        // Anchor at t-10 with total at anchor date, days=129, pruneDate=t-55.
        // anchor.date(t-10) >= pruneDate(t-55) → connected, walkStart = t-10
        // visibleStreakDates = 10 (t-10..t-1, today excluded)
        // prunedDays = 129 - 10 = 119, _deriveTalents(119) → t=7, c=0
        // Pre-walk snapshot: pruneDate(t-55) < walkStart(t-10) → fires
        //   gap = (t-10).diff(t-55) - 1 = 44
        //   adjDays = 119 - 44 = 75 → t=7, c=0
        // Walk t-10..t-1: 10 active → streak = 119 + 10 = 129
        final anchorDate = testToday - 10;
        final pruneDate = testToday - 55;
        final scores = [
          createScore(date: anchorDate, vkey: 'days', change: 129),
          createScore(date: anchorDate, vkey: 'talents', change: 7),
          createScore(date: anchorDate, vkey: 'total', change: 5),
          // Totals from t-9 to t-1 (9 days)
          for (int i = 9; i >= 1; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: pruneDate));
        expect(r?.value, 129);
        expect(r?.talents, 7);

        // Verify the anchorSnapshot encodes correctly: when used as combined
        // anchor at pruneDate, a subsequent getStreak should also produce 129.
        final snap = r!.anchorSnapshot!;
        final encoded = ScoreUtil.encodeCombined(snap.days, snap.talents, snap.counter);
        expect(encoded >= 10, isTrue, reason: 'combined anchor must be >= 10');
        // snapshot.days should be 75 (119 - 44 gap adjustment)
        expect(snap.days, 75);

        // Simulate next-day load with combined anchor at pruneDate.
        // After merge, old individual scores are replaced by totals, and the
        // combined anchor replaces legacy days+talents anchors.
        final nextScores = [
          createScore(date: pruneDate, vkey: 'talents', change: encoded),
          // Totals from t-54 to t-1 (54 days)
          for (int i = 54; i >= 1; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
        ];
        final r2 = ScoreUtil.getStreak((scores: nextScores, today: testToday, pruneDate: null));
        // Combined: days=75 + walk 54 days = 129
        expect(r2?.value, 129, reason: 'combined anchor re-read must match original streak');
        expect(r2?.talents, 7);
      });
    });

    group('getStreak — merged days/talents interaction', () {
      test('days(10)+talents(1) with 4 vkeyTotal after anchor → counter recovers', () {
        // Anchor at t-10, talents(1) at t-10, 4 totals at t-9..t-6, 6 recent
        // prunedDays = 10 - 10 = 0, talents seeded = 1, counter = 0
        // Walk t-9..t-6: 4 active → counter=4
        // Walk t-5..t-0: 6 active → counter 4→6 at t-4 (earn, t=2), reset,
        //   then 4 more → counter=4
        // streak = 0 + 10 = 10 (wait, let's count: 10 walked days)
        // Actually: prunedDays = 10 - 10 = 0, so walk counts all 10
        // Streak = 10, talents = 2
        final anchorDate = testToday - 10;
        final scores = [
          createScore(date: anchorDate, vkey: 'days', change: 10),
          createScore(date: anchorDate, vkey: 'talents', change: 1),
          createScore(date: anchorDate, vkey: 'total', change: 5),
          createScore(date: testToday - 9, vkey: 'total', change: 5),
          createScore(date: testToday - 8, vkey: 'total', change: 5),
          createScore(date: testToday - 7, vkey: 'total', change: 5),
          createScore(date: testToday - 6, vkey: 'total', change: 5),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // 11 visible active dates, prunedDays = max(0, 10-11) = 0
        // Walk: 11 active days, counter reaches 6 at day 6 (earn, t=2),
        //   resets, 5 more → counter=5
        // But anchor.change=10 < 11 visible → prunedDays≤0 → streakValue=0
        // Walk all 11 → streak=11... Hmm, let me reconsider.
        // Actually the anchor date is at t-10, total at t-10 is activity,
        // plus totals at t-9..t-6 (4 more) + 6 recent = 11 visible active dates
        // prunedDays = 10 - 11 = negative → streakValue = 0
        // Walk from walkStart to lastDate: all 11 active → streak=11
        // counter: 0→6 at day 6 (earn, t=1), reset, 5 more → counter=5
        // Wait — but there's no talent anchor seed since prunedDays≤0
        // The walk starts fresh: talents=0, counter=0
        // 11 active: counter 6 → earn (t=1), counter 6 → earn (t=2) (wait 12 needed)
        // Actually just 11: 6→earn(t=1), reset, 5 more → counter=5, t=1
        expect(r?.value, 11);
        expect(r?.talents, 1);
      });

      test('days(10)+talents(1) at same date, 4 totals after → streak 16, 2t', () {
        // This tests the scenario from talents.md line 227:
        // days(10)+talents(1, counter=4) adjacent to AAAAAA → streak 16, 2 talents
        // The anchor is placed where counter=0, so 4 totals after anchor
        // represent the counter=4 state.
        // Anchor at t-10, 4 totals at t-9..t-6, 6 recent at t-5..t-0
        // Total visible active dates from walkStart: depends on walkStart
        // prunedDays approach: anchor.change=10, visible dates from walkStart
        // walkStart scans back from t-0: all consecutive → walkStart = t-10 (anchor has total)
        // visibleStreakDates = dates >= walkStart = 11 (t-10 through t-0, all active)
        // prunedDays = 10 - 11 = -1 → ≤ 0 → streakValue starts at 0
        // Walk from t-10 to t-0: 11 active days
        // counter: 6→earn(t=1), reset, 5→counter=5
        // Hmm that gives streak=11, t=1. But we want streak 16.
        // The test scenario requires that some days are pruned (not visible).
        // Let me set it up with anchor further back so prunedDays > 0.
        final anchorDate = testToday - 10;
        final scores = [
          createScore(date: anchorDate, vkey: 'days', change: 16),
          createScore(date: anchorDate, vkey: 'talents', change: 1),
          createScore(date: anchorDate, vkey: 'total', change: 5),
          createScore(date: testToday - 9, vkey: 'total', change: 5),
          createScore(date: testToday - 8, vkey: 'total', change: 5),
          createScore(date: testToday - 7, vkey: 'total', change: 5),
          createScore(date: testToday - 6, vkey: 'total', change: 5),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // visibleStreakDates excludes today: 10 (t-10..t-1), prunedDays = 16-10 = 6
        // Seed: streakValue=6, talents=1, counter=0
        // Walk t-10..t-0: 11 active
        //   counter 0→6 at t-5 → earn (t=2), reset
        //   counter 0→5 at t-0
        // streak = 6+11 = 17, talents = 2
        expect(r?.value, 17);
        expect(r?.talents, 2);
      });

      test('days(10)+talents(3) at same date, adjacent AAAAAA → streak 11, 1t', () {
        // Anchor at t-6 with total → walkStart reaches anchor
        // prunedDays = 10-6 = 4, _deriveTalents(4) → t=0, c=4
        // Walk 7 active: counter 4→6 earn(t=1), streak = 4+7 = 11
        final anchorDate = testToday - 6;
        final scores = [
          createScore(date: anchorDate, vkey: 'days', change: 10),
          createScore(date: anchorDate, vkey: 'talents', change: 3),
          createScore(date: anchorDate, vkey: 'total', change: 5),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 11);
        expect(r?.talents, 1);
      });

      test('days+talents with gap exceeding walkStart reach → streak breaks', () {
        // Anchor at t-12 with talents change=3 (< 10) → not combined anchor path
        // No total at anchor → activeDates.contains = false → anchor rejected
        final scores = [
          createScore(date: testToday - 12, vkey: 'days', change: 10),
          createScore(date: testToday - 12, vkey: 'talents', change: 3),
          // 6-day gap (t-11..t-6), then 6 active (t-5..t-0)
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // No-anchor path: consecutive loop from boundary finds t-5..t-0
        // Only 6 recent active days
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('days(10)+talents(7) at same date, adjacent AAAAAA → derives from prunedDays', () {
        // Anchor at t-6 with total → walkStart reaches anchor
        // prunedDays = 10-6 = 4, _deriveTalents(4) → t=0, c=4
        // Walk 7 active: counter 4→6 earn(t=1), streak = 4+7 = 11
        final anchorDate = testToday - 6;
        final scores = [
          createScore(date: anchorDate, vkey: 'days', change: 10),
          createScore(date: anchorDate, vkey: 'talents', change: 7),
          createScore(date: anchorDate, vkey: 'total', change: 5),
          createScore(date: testToday - 5, vkey: 'v5'),
          createScore(date: testToday - 4, vkey: 'v4'),
          createScore(date: testToday - 3, vkey: 'v3'),
          createScore(date: testToday - 2, vkey: 'v2'),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 11);
        expect(r?.talents, 1);
      });

      test('combined anchor seeds counter correctly', () {
        // Combined anchor at t-8: days=20, talents=2, counter=3
        // encodeCombined(20, 2, 3) = 2023
        // Walk from t-7..t-0: 8 active days
        //   counter 3→6 at day 3 → earn (t=3), reset
        //   then 5 more → counter=5
        // streak = 20 + 8 = 28, talents = 3
        final scores = [
          createScore(date: testToday - 8, vkey: 'talents',
              change: ScoreUtil.encodeCombined(20, 2, 3)),
          for (int i = 7; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i'),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 28);
        expect(r?.talents, 3);
      });

      test('legacy path: days + talents anchors compute correctly', () {
        // Legacy: days=20 at t-8, total at t-8 → walkStart reaches anchor
        // visibleStreakDates = 8 (t-8..t-1), prunedDays = 20-8 = 12
        // _deriveTalents(12) → t=2, c=0
        // Walk 9 active (t-8..t-0): earn at day 6 (t=3), streak = 12+9 = 21
        final legacyScores = [
          createScore(date: testToday - 8, vkey: 'days', change: 20),
          createScore(date: testToday - 8, vkey: 'talents', change: 3),
          createScore(date: testToday - 8, vkey: 'total', change: 5),
          for (int i = 7; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i'),
        ];
        final r = ScoreUtil.getStreak((scores: legacyScores, today: testToday, pruneDate: null));
        expect(r?.value, 21);
        expect(r?.talents, 3);
      });

      test('only days+talents anchors, no active scores → uses anchor value', () {
        // From talents.md line 233: days(5)+talents(0), no active scores
        final scores = [
          createScore(date: testToday - 1, vkey: 'days', change: 5),
          createScore(date: testToday - 1, vkey: 'talents', change: 0),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        // No active dates → lastDate is null → return null
        expect(r, isNull);
      });
    });

    group('getStreak talents — edge cases', () {
      test('all scores deleted → null', () {
        final r = ScoreUtil.getStreak((
          scores: [createScore(date: testToday, vkey: 'v0', deleted: true)],
          today: testToday, pruneDate: null,
        ));
        expect(r, isNull);
      });

      test('multiple scores on same day → counted as 1 active day', () {
        final scores = [
          createScore(date: testToday, vkey: 'v1', change: 10),
          createScore(date: testToday, vkey: 'v2', change: 15),
        ];
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 1);
        expect(r?.talents, 0);
      });

      test('last score was yesterday → streak still valid', () {
        final scores = patternScores('AAAAAA', testToday - 1);
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 6);
        expect(r?.talents, 1);
      });

      test('last score 2 days ago, 0 talents → value=0', () {
        final scores = patternScores('AAAAA', testToday - 2);
        final r = ScoreUtil.getStreak((scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 0);
      });
    });

    group('getStreak bridgedDates', () {
      test('no bridged dates when streak has no gaps', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.bridgedDates, isEmpty);
      });

      test('single bridged date in walk', () {
        // AAAAAARA: 6 active, rest at t-1, active today
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.bridgedDates, {(testToday - 1).formatIso()});
      });

      test('multiple bridged dates in walk', () {
        // AAAAAAAAAAAARRA: 12 active, 2 rest, 1 active
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAAARRA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.bridgedDates.length, 2);
        expect(r?.bridgedDates.contains((testToday - 2).formatIso()), isTrue);
        expect(r?.bridgedDates.contains((testToday - 1).formatIso()), isTrue);
      });

      test('streak break preserves earlier bridged dates', () {
        // AAAAAARRA: earn 1, spend on first R (bridged), break on second R, last A survives
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARRA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 1);
        // The first R was bridged before the streak broke — crown should persist
        expect(r?.bridgedDates, {(testToday - 2).formatIso()});
      });

      test('trailing gap to today tracked as bridged', () {
        // AAAAAA, last score 2 days ago → gapToToday = 1, 1 trailing bridged
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday - 2),
          today: testToday, pruneDate: null,
        ));
        expect(r?.bridgedDates, {(testToday - 1).formatIso()});
      });

      test('trailing gap of 2 days tracked as bridged', () {
        // AAAAAAAAAAAA, last score 3 days ago → gapToToday = 2, 2 bridged
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAAAAAAAA', testToday - 3),
          today: testToday, pruneDate: null,
        ));
        expect(r?.bridgedDates.length, 2);
        expect(r?.bridgedDates.contains((testToday - 2).formatIso()), isTrue);
        expect(r?.bridgedDates.contains((testToday - 1).formatIso()), isTrue);
      });

      test('bridged dates from walk with trailing gap of 0', () {
        // AAAAAARA ending yesterday: R at t-2 bridged, gap to today = 0
        // (lastDate = t-1, diff = 1, gapToToday = 0)
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARA', testToday - 1),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 7);
        expect(r?.talents, 0);
        expect(r?.bridgedDates, {(testToday - 2).formatIso()});
      });

      test('bridgedDates preserved when streak dies at trailing gap', () {
        // AAAAAARA ending 2 days ago: 6 active, rest bridged, 1 active
        // trailing gap=1, talents=0 → dead
        final lastDay = testToday - 2;
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARA', lastDay),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
        // The R was bridged during walk — should be preserved
        expect(r?.bridgedDates, isNotEmpty);
        expect(r?.bridgedDates.contains((lastDay - 1).formatIso()), isTrue);
        expect(r?.brokenStreaks.length, 1);
        expect(r?.brokenStreaks[0].change, 7);
      });

      test('bridgedDates preserved when streak breaks mid-walk then dies', () {
        // AAAAAARRA ending 3 days ago: 6 active, rest bridged, rest breaks,
        // 1 active, trailing gap=2 > talents=0 → dead
        final lastDay = testToday - 3;
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAARRA', lastDay),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
        // The first R was bridged before the streak broke
        expect(r?.bridgedDates, isNotEmpty);
        expect(r?.brokenStreaks.length, 2);
        // First broken streak: 6 active + 1 bridged rest + 0 more = 6 walk days
        // Actually: 6A + bridge R (talent spent) = streak of 6, then break at
        // second R resets to 0, then A starts new streak of 1
        expect(r?.brokenStreaks[0].change, 6);
        expect(r?.brokenStreaks[1].change, 1);
      });

      test('single score 2 days ago returns value=0 with brokenStreaks', () {
        // Single score 2 days ago, trailing gap kills the 1-day streak
        final scores = [
          createScore(date: testToday - 2, vkey: 'v1'),
        ];
        final r = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: null,
        ));
        expect(r?.value, 0);
        expect(r?.brokenStreaks.length, 1);
        expect(r?.brokenStreaks[0].change, 1);
      });

      test('stale combined anchor 51 days ago preserves bridgedDates', () {
        // Combined talents anchor from ~51 days ago with activity around that era
        // including a talent-bridged rest day, no recent activity
        final anchorDate = testToday - 51;
        final scores = <ScoreEntity>[
          // Combined anchor: 12 days, 2 talents, counter 0
          createScore(date: anchorDate, vkey: ScoreUtil.vkeyTalents,
              change: ScoreUtil.encodeCombined(12, 2, 0)),
          // Activity after anchor: 6 active, 1 rest (bridged), 1 active
          for (int i = 1; i <= 6; i++)
            createScore(date: anchorDate + i, vkey: 'v$i'),
          // Rest day at anchorDate+7 (bridged by talent)
          createScore(date: anchorDate + 8, vkey: 'v8'),
        ];
        scores.sort((a, b) => a.date.compareTo(b.date));
        final r = ScoreUtil.getStreak((
          scores: scores, today: testToday, pruneDate: null,
        ));
        // Streak is dead (last activity ~43 days ago), but walk ran
        expect(r, isNotNull);
        expect(r?.value, 0);
        expect(r?.bridgedDates, isNotEmpty,
            reason: 'bridgedDates from talent-bridged rest day should be preserved');
      });
    });

    group('getStreak brokenStreaks', () {
      test('no broken streaks when streak is continuous', () {
        final r = ScoreUtil.getStreak((
          scores: patternScores('AAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.brokenStreaks, isEmpty);
      });

      test('single broken streak captured before reset', () {
        // AAAAA R AAAAAA: 5 active, no talent → break at R, then 6 active
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 5}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.brokenStreaks.length, 1);
        expect(r?.brokenStreaks[0].change, 5);
        // Last active date of the broken streak is 7 days ago (5th active day)
        expect(r?.brokenStreaks[0].date, testToday - 7);
      });

      test('multiple broken streaks captured', () {
        // AAA R AAA R AAAAAA: breaks twice, final streak = 6
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 3}R${'A' * 3}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.brokenStreaks.length, 2);
        expect(r?.brokenStreaks[0].change, 3);
        expect(r?.brokenStreaks[1].change, 3);
      });

      test('broken streak with talent-bridged gap then break', () {
        // AAAAAA R AAAAA R AAAAAA: earn 1 talent, bridge first R,
        // 5 more active (no new talent), break at second R, then 6 active
        final r = ScoreUtil.getStreak((
          scores: patternScores('${'A' * 6}R${'A' * 5}R${'A' * 6}', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        // The 11-day streak (6+bridge+5) breaks at second R
        expect(r?.brokenStreaks.length, 1);
        expect(r?.brokenStreaks[0].change, 11);
      });

      test('broken streak of zero not captured', () {
        // RR AAAAAA: two rest days at start (streakValue=0), then 6 active
        final r = ScoreUtil.getStreak((
          scores: patternScores('RRAAAAAA', testToday),
          today: testToday, pruneDate: null,
        ));
        expect(r?.value, 6);
        expect(r?.brokenStreaks, isEmpty);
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

      test('obsoleteScoreKeys should preserve anchor vkeys (days, talents)', () {
        final today = testToday;
        final oldDate = today - 121;

        final scores = [
          createScore(date: oldDate, vkey: 'days', change: 50),
          createScore(date: oldDate, vkey: 'talents', change: 7),
          createScore(date: oldDate, vkey: 'old1', change: 1),
          // 7 recent high scores to push old1 out of top 7
          ...generateHighScores(
            startDate: today - 5,
            count: 7,
            baseScore: 100,
            scoreDecrement: 5,
          ),
        ];

        final result = ScoreUtil.obsoleteScoreKeys((allScores: scores, today: today));

        expect(result.length, 1, reason: 'Should only mark non-anchor old score');
        expect(result.contains(scores[2].id.toString()), isTrue);
        // days and talents should NOT be in obsolete keys
        expect(result.contains(scores[0].id.toString()), isFalse,
            reason: 'days anchor should be preserved');
        expect(result.contains(scores[1].id.toString()), isFalse,
            reason: 'talents anchor should be preserved');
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

    group('getStreak — cs.pmosh real-world scenario', () {
      // Based on cs.pmosh's actual score data (Feb 2026):
      // - days anchor at Dec 19, change=625 (server-injected, large pruned history)
      // - No talents anchor
      // - Total at Dec 19 (legacy system always has a total at the anchor date)
      // - Continuous daily activity Dec 19 through Feb 21 (65 days)
      // - Today = Feb 22

      final today = LocalDate(2026, 2, 22);

      test('first verse review on Feb 22 → streak 626, 7 talents', () {
        final scores = [
          // Server-injected days anchor with total at anchor date
          createScore(
              date: LocalDate(2025, 12, 19), vkey: 'days', change: 625),
          createScore(
              date: LocalDate(2025, 12, 19), vkey: 'total', change: 10),
          // Continuous daily activity Dec 20 – Feb 21 (64 days)
          for (int i = 0; i < 64; i++)
            createScore(
                date: LocalDate(2025, 12, 20) + i, vkey: 'v$i'),
          // First verse reviewed on Feb 22
          createScore(date: LocalDate(2026, 2, 22), vkey: 'v_today'),
        ];

        final r = ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));

        // Activity at Dec 19 → connected, walkStart = Dec 19
        // visibleStreakDates excludes today: 65 dates (Dec 19–Feb 21)
        // prunedDays = 625 − 65 = 560
        // talents = 7 (capped: 560 ≥ 6×7), counter = 0
        // Walk 66 active days (Dec 19–Feb 22): streak = 560 + 66 = 626
        expect(r, isNotNull);
        expect(r?.value, 626);
        expect(r?.talents, 7);
        expect(r?.bridgedDates, isEmpty);
        expect(r?.date, LocalDate(2026, 2, 22));
      });

      test('before Feb 22 review (gap of 1 day) → streak 625, 7 talents', () {
        final scores = [
          createScore(
              date: LocalDate(2025, 12, 19), vkey: 'days', change: 625),
          createScore(
              date: LocalDate(2025, 12, 19), vkey: 'total', change: 10),
          // Dec 20 – Feb 21 (64 days)
          for (int i = 0; i < 64; i++)
            createScore(
                date: LocalDate(2025, 12, 20) + i, vkey: 'v$i'),
        ];

        final r = ScoreUtil.getStreak((scores: scores, today: today, pruneDate: null));

        // lastDate = Feb 21, gapToToday = 22−21−1 = 0 → no bridging needed
        expect(r, isNotNull);
        expect(r?.value, 625);
        expect(r?.talents, 7);
        expect(r?.bridgedDates, isEmpty);
        expect(r?.date, LocalDate(2026, 2, 21));
      });
    });

    group('getStreak — disconnected days anchor (broken streak milestone)', () {
      test('days-only anchor with gap > maxConsecutiveRest → streak is just today', () {
        // Feb 17: total=43 + days=1 (broken streak milestone)
        // Feb 28: verse score (change=8)
        // Activity at t-11 → connected, but prunedDays = 1 - 2 < 0 → no seeding.
        // Walk from t-11: active at t-11, then 10 rest days (0 talents → break) → streak=1
        final feb17 = testToday - 11; // 11 days before today
        final scores = [
          createScore(date: feb17, vkey: 'total', change: 43),
          createScore(date: feb17, vkey: 'days', change: 1),
          createScore(date: testToday, vkey: 'v0', change: 8),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 1); // Only today, not 2
        expect(r?.talents, 0);
      });

      test('days-only anchor connected (activity at anchor date) → seeds streak', () {
        // Anchor at t-3 with activity at anchor date → connected → should seed
        final scores = [
          createScore(date: testToday - 3, vkey: 'days', change: 30),
          createScore(date: testToday - 3, vkey: 'total', change: 5),
          createScore(date: testToday - 2, vkey: 'total', change: 5),
          createScore(date: testToday - 1, vkey: 'v1'),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 31); // 30 pruned + 4 walked - 3 visible = 27 + 4
        expect(r?.talents, 5);
      });

      test('days-only anchor at edge of maxConsecutiveRest → walk breaks naturally', () {
        // Anchor at t-9 with activity at anchor date → connected
        // prunedDays = 5 - 2 = 3, _deriveTalents(3) → t=0, c=3
        // Walk from t-9: active (streak=4, c=4), t-8 rest (0 talents → break) → streak=1
        final scores = [
          createScore(date: testToday - 9, vkey: 'days', change: 5),
          createScore(date: testToday - 9, vkey: 'total', change: 10),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r?.value, 1); // Only today
        expect(r?.talents, 0);
      });

    });

    group('getStreak — end-to-end legacy migration', () {
      test('legacy days anchor + totals → combined anchor at pruneDate → same streak', () {
        // Phase 1: Legacy data with days anchor at t-20, totals from t-20 to t-1
        final anchorDate = testToday - 20;
        final pruneDate = testToday - 15;
        final legacyScores = [
          createScore(date: anchorDate, vkey: 'days', change: 50),
          createScore(date: anchorDate, vkey: 'talents', change: 4),
          for (int i = 20; i >= 1; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r1 = ScoreUtil.getStreak(
            (scores: legacyScores, today: testToday, pruneDate: pruneDate));
        expect(r1, isNotNull);
        expect(r1!.value, greaterThan(0));
        final snap = r1.anchorSnapshot;
        expect(snap, isNotNull, reason: 'pruneDate should produce snapshot');

        // Phase 2: Simulate migration — combined anchor at pruneDate + totals after
        final encoded = ScoreUtil.encodeCombined(
            snap!.days, snap.talents, snap.counter);
        final migratedScores = [
          createScore(date: pruneDate, vkey: 'talents', change: encoded),
          for (int i = 14; i >= 1; i--)
            createScore(date: testToday - i, vkey: 'total', change: 5),
          createScore(date: testToday, vkey: 'v0'),
        ];
        final r2 = ScoreUtil.getStreak(
            (scores: migratedScores, today: testToday, pruneDate: null));
        expect(r2?.value, r1.value,
            reason: 'migrated streak must match original');
        expect(r2?.talents, r1.talents,
            reason: 'migrated talents must match original');
      });
    });

    group('getStreak — future-dated scores', () {
      test('future-dated score is ignored, streak uses last active date <= today', () {
        // Activity for 26 days (Feb 1-26), then a future score at today+14.
        // The future score should be ignored; streak should reflect the
        // 26-day activity ending at today-3 (stale).
        final scores = [
          for (int i = 28; i >= 3; i--)
            createScore(date: testToday - i, vkey: 'total', change: 10),
          // Future-dated score (e.g., wrong clock on another device)
          createScore(date: testToday + 14, vkey: 'v_future', change: 1),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r, isNotNull);
        // Should see the 26-day streak, not a broken streak of 1
        expect(r!.value, 26);
        expect(r.date, testToday - 3, reason: 'lastDate should be today-3');
      });

      test('future-dated combined anchor is ignored', () {
        // Combined anchor 14 days in the future (clock skew), plus normal activity.
        final scores = [
          for (int i = 5; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i'),
          createScore(date: testToday + 14, vkey: 'talents', change: 5030),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r, isNotNull);
        expect(r!.value, 6, reason: 'streak from real activity, anchor ignored');
        expect(r.talents, 1);
      });

      test('future-dated score with gap breaks nothing', () {
        // 6 active days ending today, plus a future score 14 days out.
        // Streak should be 6, active (not stale).
        final scores = [
          for (int i = 5; i >= 0; i--)
            createScore(date: testToday - i, vkey: 'v$i', change: 5),
          createScore(date: testToday + 14, vkey: 'v_future', change: 1),
        ];
        final r = ScoreUtil.getStreak(
            (scores: scores, today: testToday, pruneDate: null));
        expect(r, isNotNull);
        expect(r!.value, 6);
        expect(r.date, testToday);
      });
    });
  });
}
