import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}

class MockDateService extends Mock implements DateService {
  @override
  LocalDate get today => LocalDate(2024, 5, 15);

  @override
  Stream<LocalDate> get todayStream => Stream.value(today);
}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockReplicationBloc extends Mock implements ReplicationBloc {}

class MockConnectivityCubit extends Mock implements ConnectivityCubit {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockScoresRepository extends Mock implements ScoresRepository {
  @override
  Future<List<ScoreEntity>> updateList(List<ScoreEntity> entities) async {
    return entities;
  }
}

class MockMessageService extends Mock implements MessageService {}

class MockScoreService extends Mock implements ScoreService {}

void main() {
  final LocalDate initialDate = LocalDate(2010, 3, 24);

  group('ScoresBloc', () {
    late MockScoresRepository repository;
    late List<ScoreEntity> testScores;
    late MockDateService dateService;
    late MockCurrentAccount currentAccount;
    late MockMessageService messageService;
    late MockSettings settings;
    late MockScoreService scoreService;

    setUpAll(() {
      registerFallbackValue(const SnackBar(content: SizedBox.shrink()));
      registerFallbackValue(LocalDate.today());
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    setUp(() {
      final authBloc = MockAuthBloc();
      when(() => authBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<AuthBloc>(authBloc);
      settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      when(() => settings.putDate(any(), any())).thenAnswer((_) async {});
      I.registerSingleton<Settings>(settings);
      dateService = MockDateService();
      I.registerSingleton<DateService>(dateService);
      scoreService = MockScoreService();
      I.registerSingleton<ScoreService>(scoreService);
      final baseScore = ScoreEntity(
          vkey: 'v',
          date: dateService.today,
          accountId: 1,
          change: 1,
          modified: 0,
          modifiedBy: 0);
      testScores = [
        baseScore.copyWith(vkey: 'v3', date: dateService.today - 1, id: 3),
        baseScore.copyWith(vkey: 'v1', id: 1, change: 2),
        baseScore.copyWith(vkey: 'v2', id: 2),
        baseScore.copyWith(vkey: 'v2', id: 2),
        baseScore.copyWith(vkey: 'v3', id: 3),
      ];
      repository = MockScoresRepository();
      when(() => repository.readList(accountId: captureAny(named: 'accountId')))
          .thenAnswer((_) => Future.value(testScores.slice(0, 4)));
      I.registerSingleton<EntitiesRepository<ScoreEntity>>(repository);
      currentAccount = MockCurrentAccount();
      when(() => currentAccount.selected())
          .thenAnswer((invocation) => NeverStream());
      when(() => currentAccount.id).thenReturn(1);
      I.registerSingleton<CurrentAccount>(currentAccount);
      messageService = MockMessageService();
      I.registerSingleton<MessageService>(messageService);
    });

    blocTest<ScoresBloc, EntitiesState<ScoreEntity>>(
      'emits [EntitiesLoadSuccess()] when score is added, no message when daily goal is not reached',
      seed: () => EntitiesLoadSuccess<ScoreEntity>(
        [testScores[0], testScores[1], testScores[2]],
      ),
      setUp: () {
        when(() => currentAccount.dailyGoal).thenReturn(5);
        when(() => scoreService.mergeScores(scores: any(named: 'scores')))
            .thenAnswer((_) async => []);
      },
      build: () => ScoresBloc(),
      act: (bloc) => bloc.add(
        EntitiesAdded<ScoreEntity>([testScores[4]], persist: false),
      ),
      expect: () => [
        EntitiesLoadSuccess<ScoreEntity>(
          [testScores[0], testScores[1], testScores[2], testScores[4]],
        ),
      ],
      verify: (bloc) =>
          expectLater(bloc.goalReachedStream, emitsInOrder([initialDate]))
              .then((_) {
        verifyNever(() {
          messageService.show(any());
        });
      }),
    );

    tearDown(() {
      I.reset();
    });

    blocTest<ScoresBloc, EntitiesState<ScoreEntity>>(
      'displays message on Scored event when goal is reached',
      seed: () => EntitiesLoadSuccess<ScoreEntity>(
        [testScores[0], testScores[1], testScores[2]],
      ),
      setUp: () {
        when(() => currentAccount.dailyGoal).thenReturn(4);
        when(() => scoreService.mergeScores(scores: any(named: 'scores')))
            .thenAnswer((_) async => []);
      },
      build: () => ScoresBloc(),
      act: (bloc) => bloc.add(
        EntitiesAdded<ScoreEntity>([testScores[4]], persist: false),
      ),
      expect: () => [
        EntitiesLoadSuccess<ScoreEntity>(
          [testScores[0], testScores[1], testScores[2], testScores[4]],
        ),
      ],
      verify: (bloc) async => await expectLater(bloc.goalReachedStream,
          emitsInOrder([initialDate, dateService.today])).then((_) {
        verify(() {
          messageService.show(any());
        }).called(1);
      }),
    );

    test('merges scores when loaded with newer scores than stored in settings',
        () async {
      when(() => currentAccount.dailyGoal).thenReturn(100);
      when(() => currentAccount.selected()).thenAnswer((invocation) =>
          Stream.fromIterable(
              [Account.fromEntity(AccountEntity('test', id: 1))]));

      // Setup: Settings has no previous score date
      when(() => settings.getDate(Settings.SCORE_DATE)).thenReturn(null);

      // Setup: Score service returns merged scores
      final mergedScores = testScores.slice(0, 3);
      when(() => scoreService.mergeScores(scores: any(named: 'scores')))
          .thenAnswer((_) => Future.value(mergedScores));

      // Create a new ScoresBloc to trigger the _scoresSubscription
      final testBloc = ScoresBloc();

      // Wait for async operations to complete using expectLater instead of delay
      await expectLater(
          testBloc.stream,
          emitsInOrder([
            isA<EntitiesLoadInProgress<ScoreEntity>>(),
            isA<EntitiesLoadSuccess<ScoreEntity>>()
          ])).then((_) {
        // Verify that mergeScores was called
        verify(() => scoreService.mergeScores(scores: any(named: 'scores')))
            .called(1);

        // Verify that settings were updated with the new date
        verify(() => settings.putDate(Settings.SCORE_DATE, dateService.today))
            .called(1);
      });

      // Cleanup
      await testBloc.close();
    });

    test(
        'does not merge scores when last score date is newer than stored scores',
        () async {
      when(() => currentAccount.dailyGoal).thenReturn(100);

      // Setup: Settings has a score date newer than available scores
      when(() => settings.getDate(Settings.SCORE_DATE))
          .thenReturn(dateService.today + 1);

      // Create a new ScoresBloc to trigger the _scoresSubscription
      final testBloc = ScoresBloc();

      // Wait for async operations to complete using expectLater instead of delay
      await expectLater(testBloc.goalReachedStream, emitsInOrder([initialDate]))
          .then((_) {
        // Verify that mergeScores was not called
        verifyNever(
            () => scoreService.mergeScores(scores: any(named: 'scores')));

        // Verify that settings were not updated
        verifyNever(() => settings.putDate(Settings.SCORE_DATE, any()));
      });

      // Cleanup
      await testBloc.close();
    });
  });

  group('ScoresBloc - Real ScoreService', () {
    late MockScoresRepository repository;
    late MockDateService dateService;
    late MockCurrentAccount currentAccount;
    late MockSettings settings;

    setUpAll(() {
      registerFallbackValue(const SnackBar(content: SizedBox.shrink()));
      registerFallbackValue(LocalDate.today());
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    setUp(() {
      final authBloc = MockAuthBloc();
      when(() => authBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<AuthBloc>(authBloc);

      settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      when(() => settings.putDate(any(), any())).thenAnswer((_) async {});
      I.registerSingleton<Settings>(settings);

      dateService = MockDateService();
      I.registerSingleton<DateService>(dateService);

      // Use real ScoreService
      I.registerSingleton<ScoreService>(ScoreService());

      repository = MockScoresRepository();
      I.registerSingleton<EntitiesRepository<ScoreEntity>>(repository);

      currentAccount = MockCurrentAccount();
      when(() => currentAccount.id).thenReturn(1);
      I.registerSingleton<CurrentAccount>(currentAccount);

      // Register message service
      I.registerSingleton<MessageService>(MockMessageService());
    });

    blocTest<ScoresBloc, EntitiesState<ScoreEntity>>(
      'preserves streak of 11 when scores are merged',
      seed: () {
        // Create test scores for 11 consecutive days (today + 10 days before)
        final baseScore = ScoreEntity(
          vkey: 'verse',
          date: LocalDate(1970, 1, 1), // Placeholder date
          accountId: 1,
          change: 10,
          modified: 0,
          modifiedBy: 0,
        );

        // Create scores for 11 consecutive days
        final streakScores = List.generate(11, (index) {
          return baseScore.copyWith(
            date: dateService.today - index,
            vkey: 'verse$index',
            id: 100 + index,
          );
        });

        return EntitiesLoadSuccess<ScoreEntity>(streakScores);
      },
      setUp: () {
        final baseScore = ScoreEntity(
          vkey: 'verse',
          date: LocalDate(1970, 1, 1), // Placeholder date
          accountId: 1,
          change: 10,
          modified: 0,
          modifiedBy: 0,
        );

        // Configure mock for account daily goal
        when(() => currentAccount.dailyGoal).thenReturn(100);

        // Setup: Settings has no previous score date to force merging
        when(() => settings.getDate(Settings.SCORE_DATE)).thenReturn(null);

        // Setup repository to return our test data
        when(() => repository.readList(accountId: any(named: 'accountId')))
            .thenAnswer((invocation) {
          // Get the seed data - this is a bit of a workaround since we can't access the seed directly
          final streakScores = List.generate(11, (index) {
            return baseScore.copyWith(
              date: dateService.today - index,
              vkey: 'verse$index',
              id: 100 + index,
            );
          });
          return Future.value(streakScores);
        });

        // Prepare the account selection event that will trigger merging
        when(() => currentAccount.selected()).thenAnswer((invocation) =>
            Stream.value(Account.fromEntity(AccountEntity('test', id: 1))));
      },
      build: () => ScoresBloc(),
      act: (bloc) {
        // Merging is triggered automatically by the account selection in the bloc constructor
        // Just wait for the process to complete
      },
      wait: const Duration(milliseconds: 100), // Wait for async operations
      skip: 1,
      expect: () => [
        // The state should be updated with the merged scores
        isA<EntitiesLoadSuccess<ScoreEntity>>().having(
          (state) => state.items.any((s) => s.vkey == 'days' && s.change == 2),
          'has merged streak',
          true,
        ),
      ],
      verify: (bloc) {
        // Verify that the streak is still 11 after merging (active scores + merged streak)
        final state = bloc.state as EntitiesLoadSuccess<ScoreEntity>;
        final activeScores = state.items.where((s) => !s.deleted).toList();
        expect(activeScores.length, 3); // 2 active daily scores + 1 merged streak
      },
    );

    tearDown(() {
      I.reset();
    });
  });
}
