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
import 'dart:async'; // Add import for Completer and StreamSubscription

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
      when(() => settings.putAccountDate(any(), any(), any()))
          .thenAnswer((_) async {});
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

      // Setup: Settings has no previous score date for this account
      when(() => settings.getAccountDate(any(), Settings.SCORE_DATE))
          .thenReturn(null);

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

        // Verify that settings were updated with the new date (account-scoped)
        verify(() => settings.putAccountDate(1, Settings.SCORE_DATE, dateService.today))
            .called(1);
      });

      // Cleanup
      await testBloc.close();
    });

    test(
        'does not merge scores when already merged today',
        () async {
      when(() => currentAccount.dailyGoal).thenReturn(100);

      // Setup: Settings has today's date for this account, meaning merge already ran today
      when(() => settings.getAccountDate(any(), Settings.SCORE_DATE))
          .thenReturn(dateService.today);

      // Create a new ScoresBloc to trigger the _scoresSubscription
      final testBloc = ScoresBloc();

      // Wait for async operations to complete using expectLater instead of delay
      await expectLater(testBloc.goalReachedStream, emitsInOrder([initialDate]))
          .then((_) {
        // Verify that mergeScores was not called
        verifyNever(
            () => scoreService.mergeScores(scores: any(named: 'scores')));

        // Verify that settings were not updated
        verifyNever(() => settings.putAccountDate(any(), Settings.SCORE_DATE, any()));
      });

      // Cleanup
      await testBloc.close();
    });

    test(
        'merges scores for both accounts when switching on the same day',
        () async {
      when(() => currentAccount.dailyGoal).thenReturn(100);

      // Account 1 already merged today
      when(() => settings.getAccountDate(1, Settings.SCORE_DATE))
          .thenReturn(dateService.today);
      // Account 2 has never merged
      when(() => settings.getAccountDate(2, Settings.SCORE_DATE))
          .thenReturn(null);

      // Start with account 1 — should skip merge
      when(() => currentAccount.id).thenReturn(1);
      when(() => currentAccount.selected()).thenAnswer((_) =>
          Stream.fromIterable(
              [Account.fromEntity(AccountEntity('test', id: 1))]));

      final mergedScores = testScores.slice(0, 3);
      when(() => scoreService.mergeScores(scores: any(named: 'scores')))
          .thenAnswer((_) => Future.value(mergedScores));

      final bloc1 = ScoresBloc();

      await expectLater(
          bloc1.stream,
          emitsInOrder([
            isA<EntitiesLoadInProgress<ScoreEntity>>(),
            isA<EntitiesLoadSuccess<ScoreEntity>>(),
          ]));

      // Account 1 was already merged — mergeScores should not have been called
      verifyNever(() => scoreService.mergeScores(scores: any(named: 'scores')));
      await bloc1.close();

      // Now switch to account 2
      when(() => currentAccount.id).thenReturn(2);
      when(() => currentAccount.selected()).thenAnswer((_) =>
          Stream.fromIterable(
              [Account.fromEntity(AccountEntity('test2', id: 2))]));

      final bloc2 = ScoresBloc();

      await expectLater(
          bloc2.stream,
          emitsInOrder([
            isA<EntitiesLoadInProgress<ScoreEntity>>(),
            isA<EntitiesLoadSuccess<ScoreEntity>>(),
          ]));

      // Account 2 should have merged
      verify(() => scoreService.mergeScores(scores: any(named: 'scores')))
          .called(1);
      verify(() => settings.putAccountDate(2, Settings.SCORE_DATE, dateService.today))
          .called(1);

      await bloc2.close();
    });
  });
}
