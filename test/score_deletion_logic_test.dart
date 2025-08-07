import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class MockScoresRepository extends Mock implements ScoresRepository {}
class MockDateService extends Mock implements DateService {}
class MockUndoBloc extends Mock implements UndoBloc {}
class MockSettings extends Mock implements Settings {}
class MockL10n extends Mock implements L10n {}

void main() {
  group('Score Deletion Date Logic', () {
    late MockScoresRepository mockRepository;
    late MockDateService mockDateService;
    late MockUndoBloc mockUndoBloc;
    late MockSettings mockSettings;
    late MockL10n mockL10n;
    late ScoresBloc scoresBloc;

    setUp(() {
      mockRepository = MockScoresRepository();
      mockDateService = MockDateService();
      mockUndoBloc = MockUndoBloc();
      mockSettings = MockSettings();
      mockL10n = MockL10n();

      // Register mock dependencies
      I.registerSingleton<ScoresRepository>(mockRepository);
      I.registerSingleton<DateService>(mockDateService);
      I.registerSingleton<UndoBloc>(mockUndoBloc);
      I.registerSingleton<Settings>(mockSettings);
      I.registerSingleton<L10n>(mockL10n);

      // Setup mock returns
      when(() => mockDateService.today).thenReturn(LocalDate(2024, 5, 30));
      when(() => mockDateService.todayStream).thenAnswer((_) => Stream.value(LocalDate(2024, 5, 30)));
      when(() => mockSettings.getBool(any())).thenReturn(false);
      when(() => mockSettings.listenable(keys: any(named: 'keys'))).thenReturn(ValueNotifier({}));
      when(() => mockL10n.t8(any())).thenReturn('Mock Text');

      registerFallbackValue(EntitiesAdded<ScoreEntity>([]));
      registerFallbackValue(EntitiesUpdated<ScoreEntity>([]));
    });

    tearDown(() {
      I.reset();
    });

    test('compareTo returns correct values for LocalDate comparison', () {
      final date1 = LocalDate(2024, 5, 23);
      final date2 = LocalDate(2024, 5, 23);
      final date3 = LocalDate(2024, 5, 22);
      final date4 = LocalDate(2024, 5, 24);

      expect(date1.compareTo(date2), equals(0)); // Same date
      expect(date3.compareTo(date1), lessThan(0)); // Earlier date
      expect(date4.compareTo(date1), greaterThan(0)); // Later date
    });

    test('deletion logic correctly filters scores on or before cutoff date', () {
      // Given: May 23 as cutoff date
      final cutoffDate = LocalDate(2024, 5, 23);
      
      // Create test scores with various dates
      final scores = [
        ScoreEntity(
          id: '1',
          date: LocalDate(2024, 5, 21), // 2 days before - should be deleted
          score: 10,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '2',
          date: LocalDate(2024, 5, 22), // 1 day before - should be deleted
          score: 20,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '3',
          date: LocalDate(2024, 5, 23), // Same day - should be deleted
          score: 30,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '4',
          date: LocalDate(2024, 5, 24), // 1 day after - should be kept
          score: 40,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '5',
          date: LocalDate(2024, 5, 25), // 2 days after - should be kept
          score: 50,
          accountId: 'test',
        ),
      ];

      // Apply the deletion logic
      final scoresToDelete = scores
          .where((score) => score.date.compareTo(cutoffDate) <= 0)
          .toList();

      // Verify correct scores are marked for deletion
      expect(scoresToDelete.length, equals(3));
      expect(scoresToDelete.map((s) => s.id).toList(), equals(['1', '2', '3']));
      
      // Verify scores after cutoff date are not included
      expect(scoresToDelete.any((s) => s.id == '4'), isFalse);
      expect(scoresToDelete.any((s) => s.id == '5'), isFalse);
    });

    test('edge case: month boundary deletion works correctly', () {
      // Test deletion across month boundaries
      final cutoffDate = LocalDate(2024, 5, 1); // May 1st
      
      final scores = [
        ScoreEntity(
          id: '1',
          date: LocalDate(2024, 4, 30), // Last day of April - should be deleted
          score: 10,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '2',
          date: LocalDate(2024, 5, 1), // May 1st - should be deleted
          score: 20,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '3',
          date: LocalDate(2024, 5, 2), // May 2nd - should be kept
          score: 30,
          accountId: 'test',
        ),
      ];

      final scoresToDelete = scores
          .where((score) => score.date.compareTo(cutoffDate) <= 0)
          .toList();

      expect(scoresToDelete.length, equals(2));
      expect(scoresToDelete.map((s) => s.id).toList(), equals(['1', '2']));
    });

    test('edge case: year boundary deletion works correctly', () {
      // Test deletion across year boundaries
      final cutoffDate = LocalDate(2024, 1, 1); // Jan 1, 2024
      
      final scores = [
        ScoreEntity(
          id: '1',
          date: LocalDate(2023, 12, 31), // Last day of 2023 - should be deleted
          score: 10,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '2',
          date: LocalDate(2024, 1, 1), // Jan 1, 2024 - should be deleted
          score: 20,
          accountId: 'test',
        ),
        ScoreEntity(
          id: '3',
          date: LocalDate(2024, 1, 2), // Jan 2, 2024 - should be kept
          score: 30,
          accountId: 'test',
        ),
      ];

      final scoresToDelete = scores
          .where((score) => score.date.compareTo(cutoffDate) <= 0)
          .toList();

      expect(scoresToDelete.length, equals(2));
      expect(scoresToDelete.map((s) => s.id).toList(), equals(['1', '2']));
    });

    blocTest<ScoresBloc, EntitiesState<ScoreEntity>>(
      'ScoresBloc processes EntitiesUpdated with deleted scores correctly',
      build: () {
        // Setup repository mock to return initial scores
        when(() => mockRepository.readList(
          accountId: any(named: 'accountId'),
          since: any(named: 'since'),
        )).thenAnswer((_) async => [
          ScoreEntity(
            id: '1',
            date: LocalDate(2024, 5, 20),
            score: 10,
            accountId: 'test',
          ),
          ScoreEntity(
            id: '2',
            date: LocalDate(2024, 5, 25),
            score: 20,
            accountId: 'test',
          ),
        ]);

        when(() => mockRepository.updateList(any()))
            .thenAnswer((invocation) async => invocation.positionalArguments[0]);

        return ScoresBloc();
      },
      act: (bloc) {
        // First load the scores
        bloc.add(const EntitiesLoaded<ScoreEntity>());
        
        // Then update with deleted score
        bloc.add(EntitiesUpdated<ScoreEntity>([
          ScoreEntity(
            id: '1',
            date: LocalDate(2024, 5, 20),
            score: 10,
            accountId: 'test',
            deleted: true,
          ),
        ]));
      },
      wait: const Duration(milliseconds: 300),
      verify: (bloc) {
        // Verify that updateList was called with the deleted score
        verify(() => mockRepository.updateList(any(
          that: predicate<List<ScoreEntity>>((scores) =>
            scores.length == 1 &&
            scores[0].id == '1' &&
            scores[0].deleted == true
          ),
        ))).called(1);
      },
    );

    test('specific May 23 example - verify expected behavior', () {
      // User selects May 23 as cutoff date
      final cutoffDate = LocalDate(2024, 5, 23);
      
      // Create scores around May 23
      final scores = [
        ScoreEntity(id: '1', date: LocalDate(2024, 5, 20), score: 10, accountId: 'test'),
        ScoreEntity(id: '2', date: LocalDate(2024, 5, 21), score: 20, accountId: 'test'),
        ScoreEntity(id: '3', date: LocalDate(2024, 5, 22), score: 30, accountId: 'test'),
        ScoreEntity(id: '4', date: LocalDate(2024, 5, 23), score: 40, accountId: 'test'),
        ScoreEntity(id: '5', date: LocalDate(2024, 5, 24), score: 50, accountId: 'test'),
        ScoreEntity(id: '6', date: LocalDate(2024, 5, 25), score: 60, accountId: 'test'),
      ];

      // Apply deletion logic
      final scoresToDelete = scores
          .where((score) => score.date.compareTo(cutoffDate) <= 0)
          .toList();

      // Verify: Scores from May 23 and older are marked for deletion
      expect(scoresToDelete.length, equals(4));
      expect(
        scoresToDelete.map((s) => s.date.formatIso()).toList(),
        equals(['2024-05-20', '2024-05-21', '2024-05-22', '2024-05-23']),
      );
      
      // Verify: May 23 score is included in deletion
      expect(scoresToDelete.any((s) => s.date.formatIso() == '2024-05-23'), isTrue);
      
      // Verify: Scores after May 23 are not deleted
      final remainingScores = scores
          .where((score) => score.date.compareTo(cutoffDate) > 0)
          .toList();
      expect(remainingScores.length, equals(2));
      expect(
        remainingScores.map((s) => s.date.formatIso()).toList(),
        equals(['2024-05-24', '2024-05-25']),
      );
    });
  });
}