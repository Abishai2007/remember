import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';

class MockSettings extends Mock implements Settings {}

class MockDateService extends Mock implements DateService {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

void main() {
  group('ScoreService', () {
    late List<ScoreEntity> testScores;
    late LocalDate testDate;
    late String testKey;
    late MockDateService mockDateService;
    late ScoreService scoreService;

    setUp(() {
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      I.registerSingleton<Settings>(settings);

      mockDateService = MockDateService();
      I.registerSingleton<DateService>(mockDateService);

      final mockCurrentAccount = MockCurrentAccount();
      I.registerSingleton<CurrentAccount>(mockCurrentAccount);

      scoreService = ScoreService();

      testKey = '2021-12-02';
      testDate = LocalDate.parse(testKey);
      when(() => mockDateService.today)
          .thenReturn(LocalDate.parse('2023-10-10'));

      final baseScore = ScoreEntity(
          vkey: 'v1',
          date: testDate,
          accountId: 1,
          change: 1,
          id: 1,
          modified: 0,
          modifiedBy: 0);
      testScores = [
        baseScore.copyWith(),
        baseScore.copyWith(vkey: 'v2', id: 2, change: 2),
        baseScore.copyWith(id: 3, date: testDate + 1),
        baseScore.copyWith(id: 4, date: testDate + 2),
        baseScore.copyWith(id: 5, date: testDate + 3),
        baseScore.copyWith(id: 6, date: testDate + 4),
        baseScore.copyWith(id: 7, date: testDate + 5),
        baseScore.copyWith(id: 8, date: testDate + 6),
        baseScore.copyWith(id: 9, date: testDate + 7),
        baseScore.copyWith(id: 11, date: mockDateService.today - 2),
      ];
      //{  vkey: Psalm 16,8-11LUT,  date: Tuesday, 02 December 2014, change: 69, account: 998, id: 78503425843733, modified: 1639904742723, modifiedBy: 380628903367170, deleted: false }]
    });

    tearDown(() {
      I.reset();
    });

    test('scoreDays() should add scores', () async {
      Map<String, DayScore> result = ScoreUtil.scoreDays(testScores);
      expect(result[testKey], DayScore(testDate, 3));
    });

    test('obsoleteScoreKeys() should list obsolete score keys', () async {
      final result = ScoreUtil.obsoleteScoreKeys(
          (today: mockDateService.today, allScores: testScores));
      expect(result, ['3', '4']);
    });

    group('mergeScores', () {
      test('should return empty list when scores is empty', () async {
        final result = await scoreService.mergeScores(scores: []);
        expect(result, isEmpty);
      });

      test('should return empty list when all scores are recent', () async {
        final today = mockDateService.today;
        final recentScores = [
          ScoreEntity(vkey: 'v1', date: today - 5, accountId: 1, change: 1),
          ScoreEntity(vkey: 'v2', date: today - 3, accountId: 1, change: 2),
          ScoreEntity(vkey: 'v3', date: today - 1, accountId: 1, change: 3),
          ScoreEntity(vkey: 'total', date: today, accountId: 1, change: 10),
        ];

        final result = await scoreService.mergeScores(scores: recentScores);
        expect(result, isEmpty);
      });

      test('should merge scores older than 9 days', () async {
        final today = mockDateService.today;

        final oldDate1 = today - 15;
        final oldDate2 = today - 14;
        final recentDate = today - 5;

        final testScores = [
          // Old scores
          ScoreEntity(vkey: 'v1', date: oldDate1, accountId: 1, change: 5),
          ScoreEntity(vkey: 'v2', date: oldDate1, accountId: 1, change: 10),
          ScoreEntity(vkey: 'v3', date: oldDate2, accountId: 1, change: 7),
          // Recent score
          ScoreEntity(vkey: 'v4', date: recentDate, accountId: 1, change: 3),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Verify old verse scores are marked as deleted
        expect(result.where((s) => s.vkey == 'v1').first.deleted, isTrue);
        expect(result.where((s) => s.vkey == 'v2').first.deleted, isTrue);
        expect(result.where((s) => s.vkey == 'v3').first.deleted, isTrue);

        // Verify new total scores are created
        final oldDate1Total = result
            .where((s) => s.vkey == 'total' && s.date == oldDate1)
            .firstOrNull;
        final oldDate2Total = result
            .where((s) => s.vkey == 'total' && s.date == oldDate2)
            .firstOrNull;

        expect(oldDate1Total, isNotNull);
        expect(oldDate1Total?.change, 15); // 5 + 10

        expect(oldDate2Total, isNotNull);
        expect(oldDate2Total?.change, 7);
      });

      test('should not create duplicate total scores', () async {
        final today = mockDateService.today;

        final oldDate = today - 15;

        final testScores = [
          // Old scores with existing total
          ScoreEntity(vkey: 'v1', date: oldDate, accountId: 1, change: 5),
          ScoreEntity(vkey: 'v2', date: oldDate, accountId: 1, change: 10),
          ScoreEntity(vkey: 'total', date: oldDate, accountId: 1, change: 20),
          // Existing total
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Count total scores for oldDate
        final totalScores = result
            .where((s) => s.vkey == 'total' && s.date == oldDate && !s.deleted)
            .toList();

        // Should not be creating a new total score
        expect(totalScores, isEmpty);
      });

      test('should keep current streak', () async {
        final today = mockDateService.today;

        final testScores = [
          // 10 merged days as vkeyTotal (preserved through merge)
          ...List.generate(10, (i) => ScoreEntity(
              vkey: 'total', date: today - 19 + i, accountId: 1, change: 5)),
          ScoreEntity(vkey: 'v', date: today - 9, accountId: 1, change: 9),
          ScoreEntity(vkey: 'v', date: today - 8, accountId: 1, change: 8),
          ScoreEntity(vkey: 'v', date: today - 7, accountId: 1, change: 7),
          ScoreEntity(vkey: 'v', date: today - 6, accountId: 1, change: 6),
          ScoreEntity(vkey: 'v', date: today - 5, accountId: 1, change: 5),
          ScoreEntity(vkey: 'v', date: today - 4, accountId: 1, change: 4),
          ScoreEntity(vkey: 'v', date: today - 3, accountId: 1, change: 3),
          ScoreEntity(vkey: 'v', date: today - 2, accountId: 1, change: 2),
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Streak entirely within visible window: no anchors needed
        // (combined anchor encoded < 200 since pruneDate is before visible data)
        final newDays = result
            .where((s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);

        final talents = result
            .where((s) => s.vkey == 'talents' && !s.deleted);
        expect(talents, isEmpty);
      });

      test('should preserve broken streak as historical milestone', () async {
        final today = mockDateService.today;

        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 10),
          ScoreEntity(vkey: 'v', date: today - 9, accountId: 1, change: 9),
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old 'days' is preserved (outside streakStart range)
        final deletedDays = result
            .where((s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays, isEmpty);

        // Broken streak at today-9 gets anchored; no current streak days anchor
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted).toList();
        expect(newDays.length, 1,
            reason: 'broken streak anchor only (no current streak days anchor)');
        expect(newDays[0].change, 1, reason: 'broken streak of 1 day at today-9');

        // No talents anchor (streak entirely in visible window)
        final newTalents = result.where((s) => s.vkey == 'talents' && !s.deleted);
        expect(newTalents, isEmpty);
      });

      group('talents', () {
        test('creates talents record when streak crosses prune barrier', () async {
          final today = mockDateService.today;
          final pruneDate = today - 55;
          // Streak crossing prune barrier: totals before pruneDate + recent active
          final testScores = [
            ...List.generate(10, (i) => ScoreEntity(
                vkey: 'total', date: pruneDate - 9 + i, accountId: 1, change: 5)),
            ...List.generate(55, (i) => ScoreEntity(
                vkey: 'total', date: pruneDate + i, accountId: 1, change: 5)),
            ...List.generate(9, (i) => ScoreEntity(
                vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
          ]..sort((a, b) => a.date.compareTo(b.date));

          final result = await scoreService.mergeScores(scores: testScores);

          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          expect(talents.first.change, greaterThan(0));
        });

        test('long streak with total scores creates talents on merge', () async {
          final today = mockDateService.today;
          // 70 total scores (crosses prune barrier) + 9 recent active days
          final testScores = [
            ...List.generate(70, (i) => ScoreEntity(
                vkey: 'total', date: today - 79 + i, accountId: 1, change: 5)),
            ...List.generate(9, (i) => ScoreEntity(
                vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
          ];

          final result = await scoreService.mergeScores(scores: testScores);

          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          expect(talents.first.change, greaterThanOrEqualTo(5));
        });

        test('talents record uses encoded format (talents*10+counter)', () async {
          final today = mockDateService.today;
          // 62 consecutive days crossing prune barrier → talents at boundary
          final testScores = [
            ...List.generate(53, (i) => ScoreEntity(
                vkey: 'total', date: today - 62 + i, accountId: 1, change: 5)),
            ...List.generate(9, (i) => ScoreEntity(
                vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
          ];

          final result = await scoreService.mergeScores(scores: testScores);

          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          final decoded = ScoreUtil.decodeTalents(talents.first.change);
          expect(decoded.counter, lessThan(ScoreUtil.talentDivisor));
          // Encoded value should be >= 200 (combined format)
          expect(talents.first.change, greaterThanOrEqualTo(200));
        });

        test('short streak within visible window: broken streak anchored', () async {
          final today = mockDateService.today;
          // 2 old active days + gap + 1 recent day. No-anchor path walks from
          // boundary, capturing the 2-day broken streak at today-11.
          final testScores = [
            ScoreEntity(vkey: 'v', date: today - 12, accountId: 1, change: 1),
            ScoreEntity(vkey: 'v', date: today - 11, accountId: 1, change: 1),
            ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
          ];

          final result = await scoreService.mergeScores(scores: testScores);

          // Broken streak from the old 2-day block gets anchored
          final days = result.where((s) => s.vkey == 'days' && !s.deleted);
          expect(days.length, 1);
          expect(days.first.change, 2);
          expect(days.first.date, today - 11);
          // No talents anchor (streak entirely in visible window)
          final talents = result.where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents, isEmpty);
        });
      });

      group('merge invariant: getStreak(raw) == getStreak(merged + recent)', () {
        /// Verifies getStreak gives the same result before and after merge.
        Future<void> verifyMergeInvariant(List<ScoreEntity> rawScores) async {
          final today = mockDateService.today;
          final nineDaysAgo = today - 9;

          final rawStreak =
              ScoreUtil.getStreak((scores: rawScores, today: today, pruneDate: null));

          final mergeResult =
              await scoreService.mergeScores(scores: rawScores);

          final recentScores =
              rawScores.where((s) => s.date > nineDaysAgo).toList();
          final mergedNew =
              mergeResult.where((s) => !s.deleted).toList();
          final postMergeScores = [...recentScores, ...mergedNew]
            ..sort((a, b) => a.date.compareTo(b.date));

          final mergedStreak =
              ScoreUtil.getStreak((scores: postMergeScores, today: today, pruneDate: null));

          expect(mergedStreak?.date, rawStreak?.date,
              reason: 'date must match');
          expect(mergedStreak?.value, rawStreak?.value,
              reason: 'value must match');
          expect(mergedStreak?.talents, rawStreak?.talents,
              reason: 'talents must match');
          expect(mergedStreak?.bridgedDates, rawStreak?.bridgedDates,
              reason: 'bridgedDates must match');
        }

        List<ScoreEntity> activeDays(LocalDate start, int count) =>
            List.generate(count, (i) => ScoreEntity(
                vkey: 'v', date: start + i, accountId: 1, change: 1));

        // 12 active, 1 rest, 9 active — merge boundary splits the post-rest block
        test('AAAAAAAAAAAA·R·AAA|AAAAAA', () async {
          final today = mockDateService.today;
          final day1 = today - 22;
          final scores = [
            ...activeDays(day1, 12),
            ...activeDays(day1 + 13, 9),
          ];
          await verifyMergeInvariant(scores);
        });

        // 6 active, 1 rest, 9 active — fewer pre-rest days
        test('AAAAAA·R·AAAA|AAAAA', () async {
          final today = mockDateService.today;
          final day1 = today - 16;
          final scores = [
            ...activeDays(day1, 6),
            ...activeDays(day1 + 7, 9),
          ];
          await verifyMergeInvariant(scores);
        });

        // 5 active, 1 rest, 9 active — gap before enough consecutive days
        test('AAAAA·R·AAAA|AAAAA', () async {
          final today = mockDateService.today;
          final day1 = today - 15;
          final scores = [
            ...activeDays(day1, 5),
            ...activeDays(day1 + 6, 9),
          ];
          await verifyMergeInvariant(scores);
        });

        // 48 consecutive active days — talents reach cap
        test('48×A with merge at day 39', () async {
          final today = mockDateService.today;
          final scores = activeDays(today - 48, 48);
          await verifyMergeInvariant(scores);
        });

        // 6 active, 2 rest, 1 active — double rest breaks streak in merged region
        test('AAAAAA·RR·A', () async {
          final today = mockDateService.today;
          final day1 = today - 9;
          final scores = [
            ...activeDays(day1, 6),
            ScoreEntity(
                vkey: 'v', date: day1 + 8, accountId: 1, change: 1),
          ];
          await verifyMergeInvariant(scores);
        });
      });

      test('days anchor is read by getStreak → combined anchor created', () async {
        final today = mockDateService.today;
        final pruneDate = today - 55;
        final testScores = [
          // days anchor from previous merge — getStreak reads it directly
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 100),
          // total at the anchor date so anchor is considered valid
          ScoreEntity(vkey: 'total', date: today - 10, accountId: 1, change: 5),
          // 9 recent active days in unmerged window
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ];
        final result = await scoreService.mergeScores(scores: testScores);

        // Old days anchor deleted (within streak range)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays.length, 1);

        // Combined anchor created at pruneDate with streak state
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted && s.date == pruneDate);
        expect(newTalents.length, 1);
        expect(newTalents.first.change, greaterThanOrEqualTo(200));
      });

      test('streak continues → all same-streak anchors deleted', () async {
        final today = mockDateService.today;
        final testScores = [
          // Two previous days anchors from the same active streak
          ScoreEntity(vkey: 'days', date: today - 22, accountId: 1, change: 28),
          ScoreEntity(vkey: 'days', date: today - 20, accountId: 1, change: 30),
          // totals connecting through to recent days
          ...List.generate(13, (i) => ScoreEntity(
              vkey: 'total', date: today - 22 + i, accountId: 1, change: 5)),
          // 9 recent active days
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final result = await scoreService.mergeScores(scores: testScores);

        // Both old days anchors are deleted (within streak range)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays.length, 2,
            reason: 'both same-streak anchors should be deleted');

        // No new days anchor (current streak uses combined anchor or nothing)
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);
      });

      test('multiple stale anchors from same streak cleaned, historical preserved', () async {
        final today = mockDateService.today;
        final testScores = [
          // Historical milestone from a broken streak long ago (outside range)
          ScoreEntity(vkey: 'days', date: today - 100, accountId: 1, change: 15),
          // Three stale anchors from the current active streak
          ScoreEntity(vkey: 'days', date: today - 18, accountId: 1, change: 18),
          ScoreEntity(vkey: 'days', date: today - 17, accountId: 1, change: 19),
          ScoreEntity(vkey: 'days', date: today - 15, accountId: 1, change: 20),
          // totals connecting through
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'total', date: today - 18 + i, accountId: 1, change: 5)),
          // 9 recent active days
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final result = await scoreService.mergeScores(scores: testScores);

        // All three same-streak anchors deleted (within streak range)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays.length, 3,
            reason: 'all same-streak stale anchors should be deleted');

        // Historical milestone preserved (date today-100 is outside streak range)
        final historicalDeleted = result.where(
            (s) => s.vkey == 'days' && s.date == (today - 100) && s.deleted);
        expect(historicalDeleted, isEmpty,
            reason: 'historical milestone from broken streak should be preserved');

        // No new days anchor (combined anchor or nothing for current streak)
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);
      });

      test('streak broke → old days preserved as historical milestone', () async {
        final today = mockDateService.today;
        final testScores = [
          // Old days anchor from a previously long streak
          ScoreEntity(vkey: 'days', date: today - 50, accountId: 1, change: 40),
          // No connecting activity — streak broke
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old days record should NOT be deleted (outside streakStart range)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays, isEmpty);

        // No new days anchor for current 1-day streak (no broken streaks in walk either)
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);
      });

      test('server-injected anchor: combined anchor created at pruneDate', () async {
        final today = mockDateService.today;
        final pruneDate = today - 55;

        // Server-injected legacy anchor with large pruned history.
        // getStreak reads via legacy path, mergeScores creates combined anchor.
        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 100),
          ScoreEntity(vkey: 'total', date: today - 10, accountId: 1, change: 5),
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old days anchor deleted (within streak range)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays.length, 1);

        // Combined anchor at pruneDate
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted && s.date == pruneDate);
        expect(newTalents.length, 1);
        final decoded = ScoreUtil.decodeTalents(newTalents.first.change);
        expect(decoded.days, greaterThan(0));
      });

      test('cs.pmosh: merge creates combined anchor for long streak', () async {
        // Override today to Feb 22, 2026
        when(() => mockDateService.today)
            .thenReturn(LocalDate(2026, 2, 22));
        final today = mockDateService.today;
        final pruneDate = today - 55;

        final testScores = [
          // Isolated old activity (provides directConnection to anchor)
          ScoreEntity(vkey: 'v_old', date: today - 80, accountId: 1, change: 1),
          // days anchor ~65 days ago with large pruned history
          ScoreEntity(vkey: 'days', date: today - 65, accountId: 1, change: 625),
          // total at anchor date (so anchor is considered valid)
          ScoreEntity(vkey: 'total', date: today - 65, accountId: 1, change: 5),
          // Continuous totals bridging anchor to recent window
          ...List.generate(55, (i) => ScoreEntity(
              vkey: 'total', date: today - 64 + i, accountId: 1, change: 5)),
          // 9 recent active days (yesterday back to -9)
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v$i', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Combined anchor created at pruneDate
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted && s.date == pruneDate);
        expect(newTalents.length, 1, reason: 'should create combined anchor');
        expect(newTalents.first.change, greaterThanOrEqualTo(200),
            reason: 'combined format');

        // After merge: getStreak on combined scores returns correct value
        final combinedScores = [
          ...testScores.where((s) =>
              !ScoreUtil.anchorVkeys.contains(s.vkey) &&
              !result.any((r) => r.deleted && r.vkey == s.vkey && r.date == s.date)),
          ...result.where((s) => !s.deleted),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final streak = ScoreUtil.getStreak(
            (scores: combinedScores, today: today, pruneDate: null));
        expect(streak, isNotNull);
        // Legacy path gives ceiling value (625); with combined anchor,
        // next merge will grow correctly. First merge preserves legacy value.
        expect(streak!.value, greaterThanOrEqualTo(625));

        // Restore original mock today
        when(() => mockDateService.today)
            .thenReturn(LocalDate.parse('2023-10-10'));
      });

      test('broken streaks within visible window get anchored', () async {
        final today = mockDateService.today;

        // Pattern: 5 active, gap, 5 active, gap, active yesterday
        // First 5-day streak breaks, second 5-day streak breaks, current = 1
        final testScores = [
          // First streak: 5 days ending at today-13
          ...List.generate(5, (i) => ScoreEntity(
              vkey: 'v', date: today - 17 + i, accountId: 1, change: 1)),
          // Gap at today-12
          // Second streak: 5 days ending at today-7
          ...List.generate(5, (i) => ScoreEntity(
              vkey: 'v', date: today - 11 + i, accountId: 1, change: 1)),
          // Gap at today-6 through today-2
          // Current: 1 day
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Only broken streak anchors (no current streak days anchor)
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        expect(newDays.length, 2,
            reason: '2 broken streak anchors (no current streak anchor)');
        expect(newDays[0].change, 5);
        expect(newDays[1].change, 5);
      });

      test('broken streaks already anchored are not duplicated', () async {
        final today = mockDateService.today;

        final testScores = [
          // Existing anchor from a previous broken streak
          ScoreEntity(vkey: 'days', date: today - 13, accountId: 1, change: 5),
          // 5 active days ending at today-13 (matches existing anchor)
          ...List.generate(5, (i) => ScoreEntity(
              vkey: 'v', date: today - 17 + i, accountId: 1, change: 1)),
          // Gap at today-12
          // Current streak
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final result = await scoreService.mergeScores(scores: testScores);

        // The existing anchor for the broken streak should not be duplicated
        final brokenAnchors = result.where((s) =>
            s.vkey == 'days' && !s.deleted && s.date == (today - 13)).toList();
        expect(brokenAnchors, isEmpty,
            reason: 'existing anchor should not be duplicated');
      });

      test('should anchor broken streaks when current streak is null (gap > 8)', () async {
        final today = mockDateService.today;

        // Pattern: 5 active days, then 3 active days, then 9+ day gap to today
        // getStreak returns null (gap > 8), but broken streaks should be anchored
        final testScores = [
          // First streak: 5 days
          ...List.generate(5, (i) => ScoreEntity(
              vkey: 'v', date: today - 30 + i, accountId: 1, change: 1)),
          // Gap (today-25 missing)
          // Second streak: 3 days
          ...List.generate(3, (i) => ScoreEntity(
              vkey: 'v', date: today - 24 + i, accountId: 1, change: 1)),
          // 9+ day gap to today → currentStreak == null
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Both broken streaks should be anchored as days records
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        expect(newDays.length, 2,
            reason: 'two broken streaks should be anchored');
        expect(newDays[0].change, 5, reason: 'first broken streak of 5 days');
        expect(newDays[1].change, 3, reason: 'second broken streak of 3 days');

        // No talents existed, so nothing to delete — just verify none created
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted);
        expect(newTalents, isEmpty);
      });

      test('should delete stale combined anchor when streak is null', () async {
        final today = mockDateService.today;

        final testScores = [
          // Stale combined anchor from when streak was active
          ScoreEntity(vkey: 'talents', date: today - 55, accountId: 1, change: 250),
          // Some old activity
          ...List.generate(3, (i) => ScoreEntity(
              vkey: 'v', date: today - 20 + i, accountId: 1, change: 1)),
          // 9+ day gap to today → currentStreak == null
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Stale combined anchor should be deleted
        final deletedTalents = result.where(
            (s) => s.vkey == 'talents' && s.deleted);
        expect(deletedTalents, isNotEmpty,
            reason: 'stale combined anchor should be deleted');

        // No new talents created
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted);
        expect(newTalents, isEmpty);
      });

      test('old vkeyTotal beyond 55 days pruned during merge', () async {
        final today = mockDateService.today;
        // 8 recent high-scoring totals fill the top-7, so old low-scoring
        // totals are not protected and get pruned.
        final testScores = [
          // Old totals beyond 55-day window (low scores, not in top 7)
          ScoreEntity(vkey: 'total', date: today - 60, accountId: 1, change: 1),
          ScoreEntity(vkey: 'total', date: today - 58, accountId: 1, change: 1),
          // 8 recent totals within window that outrank the old ones
          for (int i = 50; i >= 43; i--)
            ScoreEntity(vkey: 'total', date: today - i, accountId: 1, change: 10),
          // Recent activity
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old low-scoring totals should be pruned
        final prunedOld = result.where(
            (s) => s.vkey == 'total' && s.date == (today - 60) && s.deleted);
        expect(prunedOld.length, 1, reason: 'total at -60 should be pruned');

        final prunedOld2 = result.where(
            (s) => s.vkey == 'total' && s.date == (today - 58) && s.deleted);
        expect(prunedOld2.length, 1, reason: 'total at -58 should be pruned');

        // Recent total should NOT be pruned
        final keptRecent = result.where(
            (s) => s.vkey == 'total' && s.date == (today - 50) && s.deleted);
        expect(keptRecent, isEmpty, reason: 'total at -50 should be kept');
      });

      test('top-7 high-score totals exempt from pruning', () async {
        final today = mockDateService.today;
        final testScores = [
          // Old total beyond 55-day window but highest score → exempt
          ScoreEntity(vkey: 'total', date: today - 80, accountId: 1, change: 99),
          // Old total beyond 55-day window, low score → pruned
          ScoreEntity(vkey: 'total', date: today - 70, accountId: 1, change: 1),
          // 7 recent totals within window that outrank the low-score old total
          for (int i = 50; i >= 44; i--)
            ScoreEntity(vkey: 'total', date: today - i, accountId: 1, change: 10),
          // Recent activity
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // High-scoring old total should be preserved (in top 7)
        final preserved = result.where(
            (s) => s.vkey == 'total' && s.date == (today - 80) && s.deleted);
        expect(preserved, isEmpty,
            reason: 'top high-score total should NOT be pruned');

        // Low-scoring old total should still be pruned (not in top 7)
        final pruned = result.where(
            (s) => s.vkey == 'total' && s.date == (today - 70) && s.deleted);
        expect(pruned.length, 1,
            reason: 'low-score old total should be pruned');
      });
    });
  });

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
      final result = scoreService.markOldScoresAsDeleted(scores, cutoffDate);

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
      final result = scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should return empty list
      expect(result, isEmpty);
    });

    test('returns empty list when input is empty', () async {
      // Given: Empty scores list
      final cutoffDate = mockToday - 7;
      final scores = <ScoreEntity>[];

      // When: Calling markOldScoresAsDeleted
      final result = scoreService.markOldScoresAsDeleted(scores, cutoffDate);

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
      final result = scoreService.markOldScoresAsDeleted(scores, cutoffDate);

      // Then: Should include the score exactly on cutoff date
      expect(result.length, equals(1));
      expect(result[0].id, equals(1));
      expect(result[0].deleted, isTrue);
    });
  });
}
