import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import 'package:rxdart/rxdart.dart';

// Define mock classes using mocktail
class MockHiveService extends Mock implements HiveService {}

class MockBox extends Mock implements Box<ScoreEntity> {}

class MockDateService extends Mock implements DateService {}

class MockSettings extends Mock implements Settings {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late ScoresRepositoryHive repository;
  late MockHiveService mockHive;
  late MockBox mockBox;

  setUpAll(() {
    registerFallbackValue(ScoreEntity(
        vkey: '', date: DateService().today, accountId: 0, modifiedBy: 0, change: 0));
  });

  setUp(() {
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
    final authBloc = MockAuthBloc();
    when(() => authBloc.stream).thenAnswer((_) => NeverStream());
    when(() => authBloc.state)
        .thenReturn(AccessRemote(accessToken: '', refreshToken: ''));
    I.registerSingleton<AuthBloc>(authBloc);

    mockHive = MockHiveService();
    mockBox = MockBox();
    when(() => mockBox.deleteAll(any())).thenAnswer((_) async {});
    when(() => mockBox.put(any(), any())).thenAnswer((_) async {});

    repository = ScoresRepositoryHive();

    // Mock the getBox method to return our mockBox
    when(() => mockHive.getBox<ScoreEntity>(any()))
        .thenAnswer((_) async => mockBox);
    I.registerSingleton<HiveService>(mockHive);

    // Register fallback values for ScoreEntity
    registerFallbackValue(ScoreEntity(
        accountId: 0,
        date: DateService().today,
        vkey: 'default',
        change: 0,
        modified: 0));
  });

  tearDown(() async {
    I.reset();
  });

  group('ScoresRepositoryHive', () {
    group('scorePurge', () {
      test('should not purge if last score is today or in the future',
          () async {
        final now = DateService().today;
        final scores = [
          ScoreEntity(
              accountId: 1, date: now, vkey: 'test', change: 10, modified: 0),
        ];
        when(() => mockBox.isEmpty).thenReturn(false);
        when(() => mockBox.length).thenReturn(scores.length);
        when(() => mockBox.getAt(any())).thenAnswer(
            (invoc) => scores[invoc.positionalArguments.first as int]);

        await repository.scorePurge(1);

        verifyNever(() => mockBox.deleteAll(any()));
      });

      /*test('should purge obsolete scores and aggregate daily totals', () async {
        final today = DateService().today;
        final scores = [
          ScoreEntity(
              accountId: 1,
              date: today - 11,
              vkey: 'score1',
              change: 5,
              modified: 0,
              id: 1),
          ScoreEntity(
              accountId: 1,
              date: today - 11,
              vkey: 'score2',
              change: 3,
              modified: 0,
              id: 2),
          ScoreEntity(
              accountId: 1,
              date: today - 5,
              vkey: 'score1',
              change: 2,
              modified: 0,
              id: 3),
          ScoreEntity(
              accountId: 1,
              date: today - 1,
              vkey: 'score1',
              change: 1,
              modified: 0,
              id: 4),
        ];

        final totalScoreEntity = ScoreEntity(
            accountId: 1,
            date: today - 10,
            vkey: 'total',
            change: 8,
            modified: 0,
            id: 5);
        final boxValues = scores.toList()..add(totalScoreEntity);

        when(() => mockBox.isEmpty).thenReturn(false);
        when(() => mockBox.length).thenReturn(boxValues.length);
        when(() => mockBox.values).thenReturn(boxValues);
        when(() => mockBox.getAt(any())).thenAnswer(
            (invoc) => boxValues[invoc.positionalArguments.first as int]);

        await repository.scorePurge(1);

        // Verify that obsolete scores are deleted
        verify(() => mockBox.deleteAll(['1', '2'])).called(
            1); // Assuming these are the IDs to be deleted based on ScoreUtil.obsoleteScoreKeys (which isn't mockable)

        // Verify that the daily total score is added
        verify(() => mockBox.put(any(), any())).called(1);
      });*/

      /*test('should not add daily total if it already exists', () async {
        final today = DateService().today;
        final scores = [
          ScoreEntity(
              accountId: 1,
              date: today - 10,
              vkey: 'score1',
              change: 5,
              modified: 0,
              id: 1),
          ScoreEntity(
              accountId: 1,
              date: today - 10,
              vkey: 'score2',
              change: 3,
              modified: 0,
              id: 2),
        ];

        final totalScoreEntity = ScoreEntity(
            accountId: 1,
            date: today - 10,
            vkey: 'total',
            change: 8,
            modified: 0,
            id: 5);
        final boxValues = scores.toList()..add(totalScoreEntity);

        when(() => mockBox.isEmpty).thenReturn(false);
        when(() => mockBox.length).thenReturn(boxValues.length);
        when(() => mockBox.values).thenReturn(boxValues);
        when(() => mockBox.getAt(any())).thenAnswer(
            (invoc) => boxValues[invoc.positionalArguments.first as int]);

        await repository.scorePurge(1);

        // Verify that obsolete scores are deleted
        verify(() => mockBox.deleteAll(['1', '2'])).called(1);

        // Verify that put is not called because the score already exists
        verifyNever(() => mockBox.put(any(), any()));
      });*/
    });
  });
}
