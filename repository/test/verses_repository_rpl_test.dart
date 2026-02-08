import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';

// Mock the dependencies
class MockSettings extends Mock implements Settings {}

class MockEntitiesRepositoryHive extends Mock
    implements EntitiesRepositoryHive<VerseEntity> {}

class MockEntitiesRepositoryHttp extends Mock
    implements EntitiesRepositoryHttp<VerseEntity> {}

class MockQueues extends Mock implements Queues {}

void main() {
  late MockEntitiesRepositoryHive mockHiveRepo;
  late MockEntitiesRepositoryHttp mockHttpRepo;

  setUpAll(() {
    registerFallbackValue(VerseEntity);
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(1);
    I.registerSingleton<Settings>(settings);
    final queues = MockQueues();
    when(() => queues.add(any(), any(), accountId: any(named: 'accountId')))
        .thenAnswer((_) async {});
    I.registerSingleton<Queues>(queues);
    registerFallbackValue(VerseEntity('ref', 'text'));
  });

  setUp(() {
    if (I.isRegistered<EntitiesRepositoryHive<VerseEntity>>()) {
      I.unregister<EntitiesRepositoryHive<VerseEntity>>();
    }
    if (I.isRegistered<EntitiesRepositoryHttp<VerseEntity>>()) {
      I.unregister<EntitiesRepositoryHttp<VerseEntity>>();
    }
    mockHiveRepo = MockEntitiesRepositoryHive();
    mockHttpRepo = MockEntitiesRepositoryHttp();
    when(() => mockHiveRepo.updateList(any()))
        .thenAnswer((_) async => <VerseEntity>[]);
    when(() => mockHiveRepo.entityType).thenReturn(VerseEntity);
    I.registerSingleton<EntitiesRepositoryHive<VerseEntity>>(mockHiveRepo);
    I.registerSingleton<EntitiesRepositoryHttp<VerseEntity>>(mockHttpRepo);
  });

  group('VersesRepositoryRpl - Race Condition Fix Tests', () {
    test('updateList calls onUpdate callback after queuing entities', () async {
      // Track callback invocations
      int callbackCount = 0;
      final repository = VersesRepositoryRpl(onUpdate: () => callbackCount++);

      // Mock the hive repository to return entities
      final entity1 = VerseEntity('John 3:16', 'For God so loved...', id: 1, accountId: 1);
      final entity2 = VerseEntity('John 3:17', 'For God did not send...', id: 2, accountId: 1);
      when(() => mockHiveRepo.updateList(any()))
          .thenAnswer((_) async => [entity1, entity2]);

      // Call updateList (simulates moving 2 verses to KNOWN box)
      await repository.updateList([entity1, entity2]);

      // Verify callback was invoked exactly once
      expect(callbackCount, 1);

      // Verify entities were queued
      verify(() => I<Queues>().add(VerseEntity, {1, 2}, accountId: 1))
          .called(1);
    });

    test('updateList with 107 verses queues all IDs before callback', () async {
      // Simulate the original race condition bug scenario
      final operations = <String>[];

      // Mock Queues to track when add() is called
      final mockQueues = I<Queues>() as MockQueues;
      when(() => mockQueues.add(any(), any(), accountId: any(named: 'accountId')))
          .thenAnswer((inv) async {
        final ids = inv.positionalArguments[1] as Set<int>;
        operations.add('queue:${ids.length}');
      });

      // Repository with callback that tracks order
      final repository = VersesRepositoryRpl(onUpdate: () {
        operations.add('callback');
      });

      // Create 107 verses
      final verses = List.generate(
        107,
        (i) => VerseEntity(
          'Verse $i',
          'Text $i',
          id: i,
          accountId: 1,
        ),
      );

      when(() => mockHiveRepo.updateList(any())).thenAnswer((_) async => verses);

      // Move all 107 verses (simulates DUE → KNOWN)
      await repository.updateList(verses);

      // Verify order and count
      expect(operations, ['queue:107', 'callback']);

      // Verify all 107 IDs were queued
      final capturedIds = verify(
        () => mockQueues.add(VerseEntity, captureAny(), accountId: 1),
      ).captured.single as Set<int>;
      expect(capturedIds.length, 107);
      expect(capturedIds, containsAll(List.generate(107, (i) => i)));
    });

    test('updateList queues entities before calling onUpdate callback',
        () async {
      // Track the order of operations to ensure no race condition
      final operations = <String>[];

      // Mock Queues to track when add() is called
      final mockQueues = I<Queues>() as MockQueues;
      when(() => mockQueues.add(any(), any(), accountId: any(named: 'accountId')))
          .thenAnswer((_) async {
        operations.add('queue');
      });

      // Repository with callback that tracks order
      final repository = VersesRepositoryRpl(onUpdate: () {
        operations.add('callback');
      });

      final entity = VerseEntity('Test', 'Text', id: 1, accountId: 1);
      when(() => mockHiveRepo.updateList(any())).thenAnswer((_) async => [entity]);

      await repository.updateList([entity]);

      // Critical: Queue MUST happen before callback
      // This ensures entities are in queue when debounce timer fires
      expect(operations, ['queue', 'callback']);
    });
  });
}
