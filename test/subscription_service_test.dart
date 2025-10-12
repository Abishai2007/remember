import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/entities/entities_event.dart';
import 'package:remem_me/blocs/tags/tags_bloc.dart';
import 'package:remem_me/blocs/verses/verses_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:repository/repository.dart';

class MockCollectionService extends Mock implements CollectionService {}

class MockTagsRepository extends Mock
    implements EntitiesRepository<TagEntity> {}

class MockVersesRepository extends Mock
    implements EntitiesRepository<VerseEntity> {}

class MockReplicationService extends Mock implements ReplicationService {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockSettings extends Mock implements Settings {}

class MockDateService extends Mock implements DateService {}

class MockHttpClient extends Mock implements http.Client {}

class MockTagsBloc extends Mock implements TagsBloc {}

class MockVersesBloc extends Mock implements VersesBloc {}

void main() {
  late SubscriptionService service;
  late MockCollectionService mockCollectionService;
  late MockTagsRepository mockTagRepo;
  late MockVersesRepository mockVerseRepo;
  late MockReplicationService mockReplicationService;
  late MockCurrentAccount mockCurrentAccount;
  late MockSettings mockSettings;
  late MockDateService mockDateService;
  late MockHttpClient mockHttpClient;
  late MockTagsBloc mockTagsBloc;
  late MockVersesBloc mockVersesBloc;

  final testAccount = Account.fromEntity(
    AccountEntity(
      'Test Account',
      id: 1,
      modified: 1000,
      modifiedBy: 123,
    ),
  );

  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(
        TagEntity('', id: 0, accountId: 0, modified: 0, modifiedBy: 123));
    registerFallbackValue(VerseEntity('', '',
        id: 0, accountId: 0, modified: 0, modifiedBy: 123));
    registerFallbackValue(<TagEntity>[]);
    registerFallbackValue(<VerseEntity>[]);
    registerFallbackValue(EntitiesAdded<TagEntity>([], persist: false));
    registerFallbackValue(EntitiesAdded<VerseEntity>([]));
    registerFallbackValue(EntitiesUpdated<TagEntity>([]));
    registerFallbackValue(EntitiesUpdated<VerseEntity>([]));
  });

  setUp(() {
    mockCollectionService = MockCollectionService();
    mockTagRepo = MockTagsRepository();
    mockVerseRepo = MockVersesRepository();
    mockReplicationService = MockReplicationService();
    mockCurrentAccount = MockCurrentAccount();
    mockSettings = MockSettings();
    mockDateService = MockDateService();
    mockHttpClient = MockHttpClient();
    mockTagsBloc = MockTagsBloc();
    mockVersesBloc = MockVersesBloc();

    // Reset and register dependencies
    I.reset(dispose: false);
    I.registerSingleton<CollectionService>(mockCollectionService);
    I.registerSingleton<EntitiesRepository<TagEntity>>(mockTagRepo);
    I.registerSingleton<EntitiesRepository<VerseEntity>>(mockVerseRepo);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<DateService>(mockDateService);
    I.registerSingleton<http.Client>(mockHttpClient);
    I.registerSingleton<ReplicationService>(mockReplicationService);
    I.registerSingleton<TagsBloc>(mockTagsBloc);
    I.registerSingleton<VersesBloc>(mockVersesBloc);

    // Setup default mocks
    when(() => mockCurrentAccount.state).thenReturn(testAccount);
    when(() => mockSettings.deviceId).thenReturn(123);
    when(() => mockDateService.today).thenReturn(LocalDate(2024, 1, 1));
    when(() => mockReplicationService.replicate()).thenAnswer((_) async {});
    when(() => mockTagsBloc.add(any())).thenReturn(null);
    when(() => mockVersesBloc.add(any())).thenReturn(null);

    service = SubscriptionService();
  });

  tearDown(() {
    SubscriptionService.resetInstance();
    I.reset(dispose: false);
  });

  group('subscribe()', () {
    Collection buildTestCollection() => Collection(
          1,
          'test-collection',
          'Test Collection',
          description: 'Test description',
          publisher: Publisher(
            1,
            'Publisher',
            language: const Locale('en'),
            langRef: const Locale('en'),
            referenceIncluded: false,
            topicPreferred: false,
            canon: Canon.protestant,
            fontType: FontType.Serif,
          ),
          created: LocalDate(2024, 1, 1),
          verses: [
            Verse.fromEntity(
              VerseEntity('John 3:16', 'For God so loved the world',
                  id: 100, accountId: 0, modified: 1000),
              rank: 1,
            ),
            Verse.fromEntity(
              VerseEntity('Romans 8:28', 'And we know that in all things',
                  id: 101, accountId: 0, modified: 1000),
              rank: 2,
            ),
          ],
        );

    test('creates tag and verses with origin FKs', () async {
      final testCollection = buildTestCollection();
      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => []);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => testCollection);
      when(() => mockTagRepo.create(any())).thenAnswer((_) async => TagEntity(
          'test',
          id: 10,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123));

      final result = await service.subscribe(1);

      expect(result.versesAdded, 2);
      verify(() => mockTagRepo.create(any(
          that: predicate<TagEntity>((t) =>
              t.originId == 1 && t.originRefreshed != null)))).called(1);
      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesAdded<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].originId == 1 &&
              event.entities[0].originRefreshed != null &&
              event.persist == false)))).called(1);
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesAdded<VerseEntity>>((event) =>
              event.entities.length == 2 &&
              event.entities.every((v) =>
                  v.originId != null &&
                  v.originRefreshed != null) &&
              event.persist == true)))).called(1);
      verify(() => mockReplicationService.replicate()).called(1);
    });

    test('prevents duplicate subscriptions', () async {
      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => [
                TagEntity('Existing',
                    id: 5,
                    accountId: 1,
                    modified: 1000,
                    modifiedBy: 123,
                    originId: 1)
              ]);

      expect(() => service.subscribe(1), throwsException);
    });

    test('throws exception when no account available', () async {
      when(() => mockCurrentAccount.state).thenReturn(null);

      expect(() => service.subscribe(1), throwsException);
    });
  });

  group('smartSync()', () {
    TagEntity buildTestTag() => TagEntity(
          'Test Collection',
          id: 10,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 1,
          originRefreshed: 2000,
        );

    List<VerseEntity> buildLocalVerses() => [
          VerseEntity('John 3:16', 'Old passage',
              id: 200,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123,
              originId: 100,
              originRefreshed: 2000,
              tags: {10: 'Test Collection'}),
          VerseEntity('Romans 8:28', 'User customized',
              id: 201,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123,
              originId: 101,
              originRefreshed: null, // User customized
              tags: {10: 'Test Collection'}),
        ];

    Collection buildRemoteCollection() => Collection(
          1,
          'test-collection',
          'Test Collection',
          description: 'Test description',
          publisher: Publisher(
            1,
            'Publisher',
            language: const Locale('en'),
            langRef: const Locale('en'),
            referenceIncluded: false,
            topicPreferred: false,
            canon: Canon.protestant,
            fontType: FontType.Serif,
          ),
          created: LocalDate(2024, 1, 1),
          verses: [
            Verse.fromEntity(
              VerseEntity('John 3:16', 'New passage from publisher',
                  id: 100, accountId: 0, modified: 1000),
              rank: 1,
            ),
            Verse.fromEntity(
              VerseEntity('Romans 8:28', 'Updated passage',
                  id: 101, accountId: 0, modified: 1000),
              rank: 2,
            ),
            Verse.fromEntity(
              VerseEntity('Psalm 23:1', 'New verse added',
                  id: 102, accountId: 0, modified: 1000),
              rank: 3,
            ),
          ],
        );

    test('adds new verses from publisher', () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => localVerses);
      when(() => mockVerseRepo.create(any())).thenAnswer((_) async =>
          VerseEntity('', '',
              id: 300, accountId: 1, modified: 1000, modifiedBy: 123));
      when(() => mockVerseRepo.update(any())).thenAnswer((_) async =>
          VerseEntity('', '',
              id: 200, accountId: 1, modified: 1000, modifiedBy: 123));
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      final result = await service.smartSync(10);

      expect(result.added, 1); // Psalm 23:1 added
      expect(result.updated, 1); // John 3:16 updated
      expect(result.preserved, 1); // Romans 8:28 preserved
      verify(() => mockReplicationService.replicate()).called(1);
    });

    test('updates non-customized verses', () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => localVerses);
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      await service.smartSync(10);

      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.any((v) =>
                  v.id == 200 &&
                  v.passage == 'New passage from publisher' &&
                  v.originRefreshed != null))))).called(1);
    });

    test('preserves user-customized verses (originRefreshed == null)',
        () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => localVerses);
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      final result = await service.smartSync(10);

      expect(result.preserved, 1);
      // Verify that verse 201 was NOT updated via BLoC
      verifyNever(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>(
              (event) => event.entities.any((v) => v.id == 201)))));
    });

    test('updates tag originRefreshed timestamp', () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => localVerses);
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      await service.smartSync(10);

      verify(() => mockTagRepo.update(any(
          that: predicate<TagEntity>(
              (t) => t.id == 10 && t.originRefreshed != 2000)))).called(1);
      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].originRefreshed != 2000 &&
              event.persist == false)))).called(1);
    });

    test('throws exception if tag is not a subscription', () async {
      final nonSubscriptionTag = TagEntity('Not a subscription',
          id: 10, accountId: 1, modified: 1000, modifiedBy: 123);
      when(() => mockTagRepo.read(10))
          .thenAnswer((_) async => nonSubscriptionTag);

      expect(() => service.smartSync(10), throwsException);
    });
  });

  group('hasUpdates()', () {
    TagEntity buildTestTag() => TagEntity(
          'Test Collection',
          id: 10,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 1,
          originRefreshed: 2000,
        );

    test('returns true when remote timestamp > local', () async {
      final testTag = buildTestTag();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {
                '1': {'modified': 3000}
              });

      final result = await service.hasUpdates(10);

      expect(result, true);
    });

    test('returns false when local is up to date', () async {
      final testTag = buildTestTag();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {
                '1': {'modified': 2000}
              });

      final result = await service.hasUpdates(10);

      expect(result, false);
    });

    test('returns false when collection was deleted', () async {
      final testTag = buildTestTag();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {}); // Empty response = deleted

      final result = await service.hasUpdates(10);

      expect(result, false);
    });

    test('parses nested metadata response correctly', () async {
      final testTag = buildTestTag();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {
                '1': {
                  'modified': 3000,
                  'future_field': 'can be added without breaking'
                }
              });

      final result = await service.hasUpdates(10);

      expect(result, true);
    });
  });

  group('checkAllForUpdates()', () {
    List<TagEntity> buildTestTags() => [
          TagEntity('Tag 1',
              id: 10,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123,
              originId: 1,
              originRefreshed: 2000),
          TagEntity('Tag 2',
              id: 11,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123,
              originId: 2,
              originRefreshed: 3000),
          TagEntity('Regular Tag',
              id: 12,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123), // Not a subscription
        ];

    test('batch checks all subscriptions in single API call', () async {
      final testTags = buildTestTags();
      when(() => mockCollectionService.getMetadata([1, 2]))
          .thenAnswer((_) async => {
                '1': {'modified': 2500},
                '2': {'modified': 3500},
              });

      final result = await service.checkAllForUpdates(testTags);

      expect(result.length, 2); // Only subscription tags
      expect(result[10], true); // Tag 1 has updates
      expect(result[11], true); // Tag 2 has updates
      verify(() => mockCollectionService.getMetadata([1, 2])).called(1);
    });

    test('returns map of tagId → hasUpdates', () async {
      final testTags = buildTestTags();

      when(() => mockCollectionService.getMetadata([1, 2]))
          .thenAnswer((_) async => {
                '1': {'modified': 1500},
                '2': {'modified': 4000},
              });

      final result = await service.checkAllForUpdates(testTags);

      expect(result[10], false); // No updates
      expect(result[11], true); // Has updates
    });

    test('handles nested metadata response structure', () async {
      final testTags = buildTestTags();

      when(() => mockCollectionService.getMetadata([1, 2]))
          .thenAnswer((_) async => {
                '1': {
                  'modified': 2500,
                  'subscriber_count': 10
                }, // Future fields
                '2': {'modified': 3500},
              });

      final result = await service.checkAllForUpdates(testTags);

      expect(result[10], true);
      expect(result[11], true);
    });
  });

  group('unsubscribe()', () {
    TagEntity buildTestTag() => TagEntity(
          'Test Collection',
          id: 10,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 1,
          originRefreshed: 2000,
        );

    List<VerseEntity> buildTestVerses() => [
          VerseEntity('John 3:16', 'For God so loved',
              id: 200,
              accountId: 1,
              modified: 1000,
              modifiedBy: 123,
              originId: 100,
              originRefreshed: 2000,
              tags: {10: 'Test Collection'}),
        ];

    test('keeps verses when keepVerses = true', () async {
      final testTag = buildTestTag();
      final testVerses = buildTestVerses();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => testVerses);
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      await service.unsubscribe(10, keepVerses: true);

      verify(() => mockTagRepo.update(any(
          that: predicate<TagEntity>((t) =>
              t.id == 10 &&
              t.originId == null &&
              t.originRefreshed == null)))).called(1);
      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].originId == null &&
              event.entities[0].originRefreshed == null &&
              event.persist == false)))).called(1);
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].originId == null &&
              event.entities[0].originRefreshed == null &&
              !event.entities[0].deleted &&
              event.persist == true)))).called(1);
      verify(() => mockReplicationService.replicate()).called(1);
    });

    test('soft-deletes verses when keepVerses = false', () async {
      final testTag = buildTestTag();
      final testVerses = buildTestVerses();

      when(() => mockTagRepo.read(10)).thenAnswer((_) async => testTag);
      when(() => mockVerseRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => testVerses);
      when(() => mockTagRepo.update(any())).thenAnswer((_) async => testTag);

      await service.unsubscribe(10, keepVerses: false);

      verify(() => mockTagRepo.update(
          any(that: predicate<TagEntity>((t) => t.id == 10 && t.deleted))))
          .called(1);
      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].deleted &&
              event.persist == false)))).called(1);
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].deleted &&
              event.persist == true)))).called(1);
      verify(() => mockReplicationService.replicate()).called(1);
    });
  });

  group('getSubscriptions()', () {
    test('returns only tags with originId', () async {
      final allTags = [
        TagEntity('Subscription 1',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 1),
        TagEntity('Regular Tag',
            id: 11, accountId: 1, modified: 1000, modifiedBy: 123),
        TagEntity('Subscription 2',
            id: 12,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 2),
      ];

      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => allTags);

      final result = await service.getSubscriptions();

      expect(result.length, 2);
      expect(result.every((t) => t.isFromSubscription), true);
    });

    test('excludes deleted subscriptions', () async {
      final allTags = [
        TagEntity('Active Subscription',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 1),
        TagEntity('Deleted Subscription',
            id: 11,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 2,
            deleted: true),
      ];

      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => allTags);

      final result = await service.getSubscriptions();

      expect(result.length, 1);
      expect(result[0].id, 10);
    });
  });

  group('isSubscribed()', () {
    test('returns true when subscribed to deck', () async {
      final tags = [
        TagEntity('Subscription',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 1),
      ];

      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => tags);

      final result = await service.isSubscribed(1);

      expect(result, true);
    });

    test('returns false when not subscribed', () async {
      final tags = [
        TagEntity('Subscription',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 2),
      ];

      when(() => mockTagRepo.readList(accountId: any(named: 'accountId')))
          .thenAnswer((_) async => tags);

      final result = await service.isSubscribed(1);

      expect(result, false);
    });
  });

  group('onUserEdit()', () {
    test('sets originRefreshed to null for subscription verse', () async {
      final verse = VerseEntity('John 3:16', 'For God so loved',
          id: 200,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 100,
          originRefreshed: 2000);

      await service.onUserEdit(verse);

      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].originId == 100 &&
              event.entities[0].originRefreshed == null &&
              event.persist == true)))).called(1);
    });

    test('does nothing for non-subscription verse', () async {
      final verse = VerseEntity('John 3:16', 'For God so loved',
          id: 200, accountId: 1, modified: 1000, modifiedBy: 123);

      await service.onUserEdit(verse);

      verifyNever(() => mockVersesBloc.add(any()));
    });
  });
}
