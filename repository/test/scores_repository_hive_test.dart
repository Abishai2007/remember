import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import 'package:rxdart/rxdart.dart';

// Define mock classes using mocktail
class MockHiveService extends Mock implements HiveService {}

class MockBox extends Mock implements Box<ScoreEntity> {}

class MockLazyBox extends Mock implements LazyBox<ScoreEntity> {}


class MockDateService extends Mock implements DateService {
  @override
  LocalDate get today => LocalDate(2024, 5, 15);
}

class MockSettings extends Mock implements Settings {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late ScoresRepositoryHive repository;
  late MockHiveService mockHive;
  late MockBox mockBox;
  late MockLazyBox mockLazyBox;
  late MockDateService mockDateService;

  setUpAll(() {
    registerFallbackValue(ScoreEntity(
        vkey: '',
        date: DateService().today,
        accountId: 0,
        modifiedBy: 0,
        change: 0));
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
    mockLazyBox = MockLazyBox();
    
    // Mock regular Box methods
    when(() => mockBox.deleteAll(any())).thenAnswer((_) async {});
    when(() => mockBox.put(any(), any())).thenAnswer((_) async {});
    
    // Mock LazyBox methods  
    when(() => mockLazyBox.deleteAll(any())).thenAnswer((_) async {});
    when(() => mockLazyBox.put(any(), any())).thenAnswer((_) async {});
    when(() => mockLazyBox.isEmpty).thenReturn(false);
    when(() => mockLazyBox.keys).thenReturn([]);
    when(() => mockLazyBox.get(any())).thenAnswer((_) async => null);
    

    mockDateService = MockDateService();
    I.registerSingleton<DateService>(mockDateService);

    repository = ScoresRepositoryHive();

    // Mock the getBox and getLazyBox methods
    when(() => mockHive.getBox<ScoreEntity>(any()))
        .thenAnswer((_) async => mockBox);
    when(() => mockHive.getLazyBox<ScoreEntity>(any()))
        .thenAnswer((_) async => mockLazyBox);
    I.registerSingleton<HiveService>(mockHive);

    // Register fallback values for ScoreEntity
    registerFallbackValue(ScoreEntity(
        accountId: 0,
        date: LocalDate(2023, 5, 15),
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
        final scores = [
          ScoreEntity(
              accountId: 1,
              date: mockDateService.today,
              vkey: 'test',
              change: 10,
              modified: 0),
        ];
        // Mock LazyBox since useLazyBox = true
        when(() => mockLazyBox.isEmpty).thenReturn(false);
        when(() => mockLazyBox.keys).thenReturn(['test']);
        when(() => mockLazyBox.get('test')).thenAnswer((_) async => scores[0]);

        await repository.scorePurge(1);

        verifyNever(() => mockLazyBox.deleteAll(any()));
      });

      test('should not purge if box is empty', () async {
        when(() => mockLazyBox.isEmpty).thenReturn(true);

        await repository.scorePurge(1);

        verifyNever(() => mockLazyBox.deleteAll(any()));
      });

      test('should purge if last score date is older than today', () async {
        final yesterday = mockDateService.today - 1;

        final scores = [
          ScoreEntity(
              id: 1,
              accountId: 1,
              date: yesterday,
              vkey: 'test',
              change: 10,
              modified: 0),
        ];
        when(() => mockLazyBox.isEmpty).thenReturn(false);
        when(() => mockLazyBox.keys).thenReturn(['1']);
        when(() => mockLazyBox.get('1')).thenAnswer((_) async => scores[0]);

        // This will use the actual ScoreUtil.obsoleteScoreKeys
        await repository.scorePurge(1);

        // The ScoreUtil.obsoleteScoreKeys would return the keys to delete
        // For this test, it would return an empty list since there's only one score per vkey
        verify(() => mockLazyBox.deleteAll(any())).called(1);
      });

      test('should handle null return when getting the last score date',
          () async {
        when(() => mockLazyBox.isEmpty).thenReturn(false);
        when(() => mockLazyBox.keys).thenReturn(['1']);
        when(() => mockLazyBox.get('1')).thenAnswer((_) async => null);

        await repository.scorePurge(1);

        verifyNever(() => mockLazyBox.deleteAll(any()));
      });

      test('should not purge new scores or high scores', () async {
        final scores = [
          ScoreEntity(
              id: 1,
              accountId: 1,
              date: LocalDate(2023, 5, 10),
              vkey: 'test1',
              change: 5,
              modified: 0),
          // new score:
          ScoreEntity(
              id: 2,
              accountId: 1,
              date: mockDateService.today - 1,
              vkey: 'test1',
              change: 10,
              modified: 0),
          // high scores:
          ScoreEntity(
              id: 11,
              accountId: 1,
              date: LocalDate(2023, 1, 1),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 12,
              accountId: 1,
              date: LocalDate(2023, 1, 2),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 13,
              accountId: 1,
              date: LocalDate(2023, 1, 3),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 14,
              accountId: 1,
              date: LocalDate(2023, 1, 4),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 15,
              accountId: 1,
              date: LocalDate(2023, 1, 5),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 16,
              accountId: 1,
              date: LocalDate(2023, 1, 6),
              vkey: 'total',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 17,
              accountId: 1,
              date: LocalDate(2023, 1, 7),
              vkey: 'notMerged1',
              change: 100,
              modified: 0),
          ScoreEntity(
              id: 18,
              accountId: 1,
              date: LocalDate(2023, 1, 7),
              vkey: 'notMerged2',
              change: 100,
              modified: 0),
        ];

        when(() => mockLazyBox.isEmpty).thenReturn(false);
        when(() => mockLazyBox.keys).thenReturn(['1', '2', '11', '12', '13', '14', '15', '16', '17', '18']);
        
        // Mock getting individual scores
        when(() => mockLazyBox.get('1')).thenAnswer((_) async => scores[0]);
        when(() => mockLazyBox.get('2')).thenAnswer((_) async => scores[1]);
        when(() => mockLazyBox.get('11')).thenAnswer((_) async => scores[2]);
        when(() => mockLazyBox.get('12')).thenAnswer((_) async => scores[3]);
        when(() => mockLazyBox.get('13')).thenAnswer((_) async => scores[4]);
        when(() => mockLazyBox.get('14')).thenAnswer((_) async => scores[5]);
        when(() => mockLazyBox.get('15')).thenAnswer((_) async => scores[6]);
        when(() => mockLazyBox.get('16')).thenAnswer((_) async => scores[7]);
        when(() => mockLazyBox.get('17')).thenAnswer((_) async => scores[8]);
        when(() => mockLazyBox.get('18')).thenAnswer((_) async => scores[9]);

        // The actual ScoreUtil.obsoleteScoreKeys would identify the first score as obsolete
        await repository.scorePurge(1);

        // Verify deleteAll is called with the correct key
        verify(() => mockLazyBox.deleteAll(['1'])).called(1);
      });
    });
  });
}
