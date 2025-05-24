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
        expect(
            result?.change, equals(2)); // Only the last 2 days are consecutive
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
        expect(
            result?.change, equals(7)); // 5 from merged streak + 2 recent days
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
  });
}
