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

        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 10),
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

        // Verify a new streak entity is created and the old one is deleted
        final streaks = result
            .where((s) => s.vkey == 'days' && s.date == (today - 10)).toList();
        expect(streaks.length, equals(2));
        expect(streaks, containsAll([
          isA<ScoreEntity>().having((score) => score.deleted, 'deleted streak', isTrue),
          isA<ScoreEntity>().having((score) => score.deleted, 'new streak', isFalse),
        ]));
      });

      test('should remove broken streak', () async {
        final today = mockDateService.today;

        final testScores = [
          ScoreEntity(vkey: 'days', date: today - 10, accountId: 1, change: 10),
          ScoreEntity(vkey: 'v', date: today - 9, accountId: 1, change: 9),
          ScoreEntity(vkey: 'v', date: today - 1, accountId: 1, change: 1),
        ];

        final result = await scoreService.mergeScores(scores: testScores);

        // Verify no new streak entity is created and the old one is deleted
        final streaks = result
            .where((s) => s.vkey == 'days' && s.date == (today - 10)).toList();
        expect(streaks.length, equals(1));
        expect(streaks, containsAll([
          isA<ScoreEntity>().having((score) => score.deleted, 'deleted streak', isTrue),
        ]));// streak should be deleted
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
