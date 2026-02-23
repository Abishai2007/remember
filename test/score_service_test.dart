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
      expect(result, ['9']);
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
        final nineDaysAgo = today - 9;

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

        // New 'days' created with full streak value (19)
        final newDays = result
            .where((s) => s.vkey == 'days' && !s.deleted);
        expect(newDays.length, 1);
        expect(newDays.first.change, 19);

        // 'talents' record created
        final talents = result
            .where((s) => s.vkey == 'talents' && !s.deleted);
        expect(talents.length, 1);
        expect(talents.first.change, greaterThanOrEqualTo(0));
      });

      test('should preserve broken streak as historical milestone', () async {
        final today = mockDateService.today;

        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 10),
          ScoreEntity(vkey: 'v', date: today - 9, accountId: 1, change: 9),
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old 'days' is preserved as historical milestone (not deleted)
        final deletedDays = result
            .where((s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays, isEmpty);

        // No new 'days' or 'talents' created (streak too short)
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);
        final newTalents = result.where((s) => s.vkey == 'talents' && !s.deleted);
        expect(newTalents, isEmpty);
      });

      group('talents', () {
        test('creates talents record during merge', () async {
          final today = mockDateService.today;
          // 20 consecutive days ending yesterday → streak 20, 3 talents.
          final testScores = List.generate(20, (i) => ScoreEntity(
              vkey: 'v', date: today - 20 + i, accountId: 1, change: 1));

          final result = await scoreService.mergeScores(scores: testScores);

          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          expect(talents.first.change, greaterThan(0));
        });

        test('long streak with total scores creates talents on merge', () async {
          final today = mockDateService.today;
          // 30 total scores + 9 recent active days = 39 consecutive
          final testScores = [
            ...List.generate(30, (i) => ScoreEntity(
                vkey: 'total', date: today - 39 + i, accountId: 1, change: 5)),
            ...List.generate(9, (i) => ScoreEntity(
                vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
          ];

          final result = await scoreService.mergeScores(scores: testScores);

          // 'talents' record created
          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          // 39 consecutive: 39~/6 = 6 talents
          expect(talents.first.change, greaterThanOrEqualTo(5));
        });

        test('talents record uses encoded format (talents*10+counter)', () async {
          final today = mockDateService.today;
          // 14 old days (all within visible window, none before pruneDate).
          // _computeMergeTalents walks to pruneDate: no activity → (0, 0).
          // The encoded value should still use the new format (>= 100).
          final testScores = List.generate(14, (i) => ScoreEntity(
              vkey: 'v', date: today - 14 + i, accountId: 1, change: 1));

          final result = await scoreService.mergeScores(scores: testScores);

          final talents = result
              .where((s) => s.vkey == 'talents' && !s.deleted);
          expect(talents.length, 1);
          final decoded = ScoreUtil.decodeTalents(talents.first.change);
          expect(decoded.counter, lessThan(ScoreUtil.talentDivisor));
          // Encoded value should be >= 100 (new format)
          expect(talents.first.change, greaterThanOrEqualTo(100));
        });

        test('short streak does not create days or talents', () async {
          final today = mockDateService.today;
          // 3 old days, no streak > 9.
          final testScores = [
            ScoreEntity(vkey: 'v', date: today - 12, accountId: 1, change: 1),
            ScoreEntity(vkey: 'v', date: today - 11, accountId: 1, change: 1),
            ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
          ];

          final result = await scoreService.mergeScores(scores: testScores);

          final days = result.where((s) => s.vkey == 'days' && !s.deleted);
          expect(days, isEmpty);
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
              ScoreUtil.getStreak((scores: rawScores, today: today));

          final mergeResult =
              await scoreService.mergeScores(scores: rawScores);

          final recentScores =
              rawScores.where((s) => s.date > nineDaysAgo).toList();
          final mergedNew =
              mergeResult.where((s) => !s.deleted).toList();
          final postMergeScores = [...recentScores, ...mergedNew]
            ..sort((a, b) => a.date.compareTo(b.date));

          final mergedStreak =
              ScoreUtil.getStreak((scores: postMergeScores, today: today));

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

      test('days anchor is read by getStreak (no synthetic vkeyTotal needed)', () async {
        final today = mockDateService.today;
        final nineDaysAgo = today - 9;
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

        // getStreak reads the days anchor directly → streak > 9 → new days created
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays.length, 1);
        // Full streak value stored
        expect(newDays.first.change, greaterThanOrEqualTo(90));
      });

      test('streak continues → old days deleted, new days with full streak', () async {
        final today = mockDateService.today;
        final nineDaysAgo = today - 9;
        final testScores = [
          // Previous days anchor
          ScoreEntity(vkey: 'days', date: today - 20, accountId: 1, change: 30),
          // totals connecting through to recent days
          ...List.generate(11, (i) => ScoreEntity(
              vkey: 'total', date: today - 20 + i, accountId: 1, change: 5)),
          // 9 recent active days
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old days anchor is deleted
        final oldDays = result.where(
            (s) => s.vkey == 'days' && s.date == (today - 20));
        expect(oldDays.length, 1);
        expect(oldDays.first.deleted, isTrue);

        // New days anchor with full streak value
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays.length, 1);
        expect(newDays.first.change, greaterThan(9));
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

        // Old days record should NOT be deleted (historical milestone)
        final deletedDays = result.where(
            (s) => s.vkey == 'days' && s.deleted);
        expect(deletedDays, isEmpty);

        // No new days anchor created (streak ≤ 9)
        final newDays = result.where((s) => s.vkey == 'days' && !s.deleted);
        expect(newDays, isEmpty);
      });

      test('anchor ceiling: increments when getStreak hits ceiling', () async {
        final today = mockDateService.today;
        final pruneDate = today - 55;

        // Server-injected anchor with large pruned history (like Josh's case).
        // Only 9 recent active days visible, so getStreak returns anchor.change
        // (ceiling). mergeScores should detect and increment by 1.
        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 100),
          ScoreEntity(vkey: 'total', date: today - 10, accountId: 1, change: 5),
          // 9 recent active days (yesterday back to -9)
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        final newDays = result.where(
            (s) => s.vkey == 'days' && s.date == pruneDate && !s.deleted);
        expect(newDays.length, 1);
        // Should be 101 (old anchor 100 + 1), not capped at 100
        expect(newDays.first.change, 101);
      });

      test('anchor ceiling: no increment when streak grows past anchor (normal user)', () async {
        final today = mockDateService.today;
        final nineDaysAgo = today - 9;

        // Normal user: anchor at 15, with enough visible data for getStreak
        // to compute a fresh value > anchor (prunedDays <= 0).
        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 20, accountId: 1, change: 15),
          // Totals connecting through to recent days (11 days of totals)
          ...List.generate(11, (i) => ScoreEntity(
              vkey: 'total', date: today - 20 + i, accountId: 1, change: 5)),
          // 9 recent active days (yesterday, not today — mergeScores requires last < today)
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays.length, 1);
        // getStreak computes fresh value > old anchor, so no ceiling increment
        // The value should be the computed streak, not oldAnchor + 1
        expect(newDays.first.change, greaterThan(15));
      });

      test('anchor ceiling: no increment when getStreak returns less than anchor', () async {
        final today = mockDateService.today;
        final nineDaysAgo = today - 9;

        // Old anchor 100, but getStreak returns less (e.g. streak broke
        // visibly — no activity at/before anchor date, so anchor unused).
        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 20, accountId: 1, change: 100),
          // NO total/activity at anchor date → useAnchor = false in getStreak
          // 12 active days (-12 through -1) — fresh streak of 12
          ...List.generate(12, (i) => ScoreEntity(
              vkey: 'v', date: today - 12 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Streak is 12 (> 9), so days anchor is created
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted);
        expect(newDays.length, 1);
        // Should be 12 (fresh streak), NOT 101 (old anchor + 1)
        expect(newDays.first.change, 12);
      });

      test('cs.pmosh: merge bumps anchor 625→626 after first review on Feb 22', () async {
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
          // Continuous totals bridging anchor to recent window (like real scenario)
          ...List.generate(55, (i) => ScoreEntity(
              vkey: 'total', date: today - 64 + i, accountId: 1, change: 5)),
          // 9 recent active days (yesterday back to -9)
          ...List.generate(9, (i) => ScoreEntity(
              vkey: 'v$i', date: today - 9 + i, accountId: 1, change: 1)),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // 1. New days anchor at pruneDate with change: 626 (ceiling increment)
        final newDays = result.where(
            (s) => s.vkey == 'days' && !s.deleted && s.date == pruneDate);
        expect(newDays.length, 1, reason: 'should create new days anchor at pruneDate');
        expect(newDays.first.change, 626,
            reason: 'ceiling hit → anchor bumped from 625 to 626');

        // 2. New talents anchor should be created at pruneDate
        final newTalents = result.where(
            (s) => s.vkey == 'talents' && !s.deleted && s.date == pruneDate);
        expect(newTalents.length, 1, reason: 'should create talents anchor');

        // 3. After merge: getStreak on combined scores returns 626
        // Build combined list: non-deleted original scores + new from merge
        final combinedScores = [
          ...testScores.where((s) =>
              !ScoreUtil.anchorVkeys.contains(s.vkey) &&
              !result.any((r) => r.deleted && r.vkey == s.vkey && r.date == s.date)),
          ...result.where((s) => !s.deleted),
        ]..sort((a, b) => a.date.compareTo(b.date));

        final streak = ScoreUtil.getStreak(
            (scores: combinedScores, today: today));
        expect(streak, isNotNull);
        expect(streak?.value, 626,
            reason: 'post-merge getStreak should return 626');

        // Restore original mock today
        when(() => mockDateService.today)
            .thenReturn(LocalDate.parse('2023-10-10'));
      });

      test('old vkeyTotal beyond 55 days pruned during merge', () async {
        final today = mockDateService.today;
        final testScores = [
          // Old totals beyond 55-day window
          ScoreEntity(vkey: 'total', date: today - 60, accountId: 1, change: 5),
          ScoreEntity(vkey: 'total', date: today - 58, accountId: 1, change: 3),
          // Recent total within window
          ScoreEntity(vkey: 'total', date: today - 50, accountId: 1, change: 4),
          // Recent activity
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Old totals should be pruned (marked deleted)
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
