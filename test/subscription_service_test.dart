import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/accounts/accounts_bloc.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/entities/entities_event.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/blocs/tags/tags_bloc.dart';
import 'package:remem_me/blocs/undo/undo_bloc.dart';
import 'package:remem_me/blocs/undo/undo_event.dart';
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

class MockAccountsRepository extends Mock
    implements EntitiesRepository<AccountEntity> {}

class MockReplicationService extends Mock implements ReplicationService {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockSettings extends Mock implements Settings {}

class MockDateService extends Mock implements DateService {}

class MockHttpClient extends Mock implements http.Client {}

class MockTagsBloc extends Mock implements TagsBloc {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockAccountsBloc extends Mock implements AccountsBloc {}

class MockUndoBloc extends Mock implements UndoBloc {}

class MockL10n extends Mock implements L10n {}

void main() {
  late SubscriptionService service;
  late MockCollectionService mockCollectionService;
  late MockTagsRepository mockTagRepo;
  late MockAccountsRepository mockAccountRepo;
  late MockReplicationService mockReplicationService;
  late MockCurrentAccount mockCurrentAccount;
  late MockSettings mockSettings;
  late MockDateService mockDateService;
  late MockHttpClient mockHttpClient;
  late MockTagsBloc mockTagsBloc;
  late MockVersesBloc mockVersesBloc;
  late MockAccountsBloc mockAccountsBloc;
  late MockUndoBloc mockUndoBloc;
  late MockL10n mockL10n;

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
    registerFallbackValue(
        AccountEntity('', id: 0, modified: 0, modifiedBy: 123));
    registerFallbackValue(<TagEntity>[]);
    registerFallbackValue(<VerseEntity>[]);
    registerFallbackValue(<AccountEntity>[]);
    registerFallbackValue(EntitiesAdded<TagEntity>([], persist: false));
    registerFallbackValue(EntitiesAdded<VerseEntity>([]));
    registerFallbackValue(EntitiesUpdated<TagEntity>([]));
    registerFallbackValue(EntitiesUpdated<VerseEntity>([]));
    registerFallbackValue(EntitiesUpdated<AccountEntity>([]));
    registerFallbackValue(Undo(EntityAction.create, <TagEntity>[
      TagEntity('', id: 0, accountId: 0, modified: 0, modifiedBy: 123)
    ]));
    registerFallbackValue(<Undo>[]);
    registerFallbackValue(UndoAdded(<Undo>[]));
  });

  // Helper function to mock BLoC state with test data
  void mockBlocState({List<TagEntity>? tags, List<VerseEntity>? verses}) {
    if (tags != null) {
      when(() => mockTagsBloc.state)
          .thenReturn(EntitiesLoadSuccess<TagEntity>(tags));
    }
    if (verses != null) {
      when(() => mockVersesBloc.state).thenReturn(EntitiesLoadSuccess<Verse>(
          verses.map((v) => Verse.fromEntity(v)).toList()));
    }
  }

  setUp(() {
    mockCollectionService = MockCollectionService();
    mockTagRepo = MockTagsRepository();
    mockAccountRepo = MockAccountsRepository();
    mockReplicationService = MockReplicationService();
    mockCurrentAccount = MockCurrentAccount();
    mockSettings = MockSettings();
    mockDateService = MockDateService();
    mockHttpClient = MockHttpClient();
    mockTagsBloc = MockTagsBloc();
    mockVersesBloc = MockVersesBloc();
    mockAccountsBloc = MockAccountsBloc();
    mockUndoBloc = MockUndoBloc();
    mockL10n = MockL10n();

    // Reset and register dependencies
    I.reset(dispose: false);
    I.registerSingleton<CollectionService>(mockCollectionService);
    I.registerSingleton<EntitiesRepository<TagEntity>>(mockTagRepo);
    I.registerSingleton<EntitiesRepository<AccountEntity>>(mockAccountRepo);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<DateService>(mockDateService);
    I.registerSingleton<http.Client>(mockHttpClient);
    I.registerSingleton<ReplicationService>(mockReplicationService);
    I.registerSingleton<TagsBloc>(mockTagsBloc);
    I.registerSingleton<VersesBloc>(mockVersesBloc);
    I.registerSingleton<AccountsBloc>(mockAccountsBloc);
    I.registerSingleton<UndoBloc>(mockUndoBloc);
    I.registerSingleton<L10n>(mockL10n);

    // Setup default mocks
    when(() => mockCurrentAccount.state).thenReturn(testAccount);
    when(() => mockSettings.deviceId).thenReturn(123);
    when(() => mockDateService.today).thenReturn(LocalDate(2024, 1, 1));
    when(() => mockReplicationService.replicate()).thenAnswer((_) async {});
    when(() => mockTagsBloc.add(any())).thenReturn(null);
    when(() => mockVersesBloc.add(any())).thenReturn(null);
    when(() => mockAccountsBloc.add(any())).thenReturn(null);
    when(() => mockTagsBloc.state)
        .thenReturn(const EntitiesLoadSuccess<TagEntity>([]));
    when(() => mockVersesBloc.state)
        .thenReturn(const EntitiesLoadSuccess<Verse>([]));
    when(() => mockTagsBloc.stream).thenAnswer((_) =>
        Stream.value(const EntitiesLoadSuccess<TagEntity>([])));
    when(() => mockVersesBloc.stream)
        .thenAnswer((_) => Stream.value(const EntitiesLoadSuccess<Verse>([])));
    when(() => mockL10n.t8('Subscription.alreadySubscribed'))
        .thenReturn('Already subscribed to this collection');
    when(() => mockL10n.t8('Subscription.notFound'))
        .thenReturn('Subscription not found');
    when(() => mockL10n.t8('Subscription.emptyCollection'))
        .thenReturn('Collection is empty');

    service = SubscriptionService();
  });

  tearDown(() {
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
          modified: 1000,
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
      // Start with empty BLoC state (no existing subscriptions)
      mockBlocState(tags: []);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => testCollection);
      when(() => mockTagRepo.create(any())).thenAnswer((_) async =>
          TagEntity('Test Collection',
              id: 10,
              accountId: 1,
              originId: 1,
              modified: 1000,
              modifiedBy: 123,
              originRefreshed: 2000));

      final result = await service.subscribe(1);

      expect(result.versesAdded, 2);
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
    });

    test('updates account.importedDecks on subscribe', () async {
      final testCollection = buildTestCollection();
      mockBlocState(tags: []);

      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => testCollection);
      when(() => mockTagRepo.create(any())).thenAnswer((_) async =>
          TagEntity('Test Collection',
              id: 10,
              accountId: 1,
              originId: 1,
              modified: 1000,
              modifiedBy: 123,
              originRefreshed: 2000));

      await service.subscribe(1);

      // Verify AccountsBloc was notified with persist: true (default)
      verify(() => mockAccountsBloc.add(any(
          that: predicate<EntitiesUpdated<AccountEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].importedDecks.contains(1) &&
              event.persist == true)))).called(1);
    });

    test('prevents duplicate subscriptions', () {
      mockBlocState(tags: [
        TagEntity('Existing',
            id: 5,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 1)
      ]);

      expect(() => service.subscribe(1), throwsA(isA<MessageException>()));
    });

    test('throws exception when no account available', () async {
      when(() => mockCurrentAccount.state).thenReturn(null);

      expect(() => service.subscribe(1), throwsA(isA<MessageException>()));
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
          modified: 3000,
          verses: [
            Verse.fromEntity(
              VerseEntity('John 3:16', 'New passage from publisher',
                  id: 100, accountId: 0, modified: 3000),
              rank: 1,
            ),
            Verse.fromEntity(
              VerseEntity('Romans 8:28', 'Updated passage',
                  id: 101, accountId: 0, modified: 3000),
              rank: 2,
            ),
            Verse.fromEntity(
              VerseEntity('Psalm 23:1', 'New verse added',
                  id: 102, accountId: 0, modified: 3000),
              rank: 3,
            ),
          ],
        );

    test('adds new verses from publisher', () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      mockBlocState(tags: [testTag], verses: localVerses);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);

      final result = await service.smartSync(10);

      expect(result.added, 1); // Psalm 23:1 added
      expect(result.updated, 1); // John 3:16 updated
      expect(result.preserved, 1); // Romans 8:28 preserved
    });

    test('updates non-customized verses', () async {
      final testTag = buildTestTag();
      final localVerses = buildLocalVerses();
      final remoteCollection = buildRemoteCollection();

      mockBlocState(tags: [testTag], verses: localVerses);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);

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

      mockBlocState(tags: [testTag], verses: localVerses);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);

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

      mockBlocState(tags: [testTag], verses: localVerses);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => remoteCollection);

      await service.smartSync(10);

      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].originRefreshed != 2000 &&
              event.persist == true)))).called(1);
    });

    test('throws exception if tag is not a subscription', () async {
      final nonSubscriptionTag = TagEntity('Not a subscription',
          id: 10, accountId: 1, modified: 1000, modifiedBy: 123);
      mockBlocState(tags: [nonSubscriptionTag]);

      expect(() => service.smartSync(10), throwsA(isA<MessageException>()));
    });

    test('undo stores original verse values when updating', () async {
      final testTag = TagEntity(
        'Test Collection',
        id: 10,
        accountId: 1,
        modified: 1000,
        modifiedBy: 123,
        originId: 1,
        originRefreshed: 2000,
      );
      final localVerse = VerseEntity(
        'John 3:16',
        'Original passage',
        id: 200,
        accountId: 1,
        modified: 1000,
        modifiedBy: 123,
        originId: 100,
        originRefreshed: 2000,
        topic: 'Original topic',
        tags: {10: 'Test Collection'},
      );

      mockBlocState(tags: [testTag], verses: [localVerse]);
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => Collection(
                1,
                'test-collection',
                'Test Collection',
                description: 'Test',
                publisher: Publisher(1, 'Publisher',
                    language: const Locale('en'),
                    langRef: const Locale('en'),
                    referenceIncluded: false,
                    topicPreferred: false,
                    canon: Canon.protestant,
                    fontType: FontType.Serif),
                created: LocalDate(2024, 1, 1),
                modified: 3000,
                verses: [
                  Verse.fromEntity(
                    VerseEntity('John 3:16', 'New passage from publisher',
                        id: 100, accountId: 0, modified: 3000, topic: 'New topic'),
                    rank: 1,
                  ),
                ],
              ));
      when(() => mockUndoBloc.add(any())).thenReturn(null);

      await service.smartSync(10);

      // Verify undo stores ORIGINAL values, not updated values
      verify(() => mockUndoBloc.add(any(
          that: predicate<UndoAdded>((event) {
            final verseUndo = event.undos.firstWhere(
              (u) =>
                  u.action == EntityAction.update &&
                  u.entities.isNotEmpty &&
                  u.entities.first is VerseEntity,
              orElse: () => throw StateError('No verse undo found'),
            );
            final verse = verseUndo.entities.first as VerseEntity;
            return verse.passage == 'Original passage' &&
                verse.topic == 'Original topic';
          })))).called(1);
    });

    test('undo stores original verse values when deleting', () async {
      final testTag = TagEntity(
        'Test Collection',
        id: 10,
        accountId: 1,
        modified: 1000,
        modifiedBy: 123,
        originId: 1,
        originRefreshed: 2000,
      );
      // Local verse that will be deleted (publisher removed it)
      final localVerse = VerseEntity(
        'Removed verse',
        'This verse was removed by publisher',
        id: 200,
        accountId: 1,
        modified: 1000,
        modifiedBy: 123,
        originId: 100,
        originRefreshed: 2000,
        tags: {10: 'Test Collection'},
      );

      mockBlocState(tags: [testTag], verses: [localVerse]);
      // Remote collection doesn't include verse 100 anymore
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => Collection(
                1,
                'test-collection',
                'Test Collection',
                description: 'Test',
                publisher: Publisher(1, 'Publisher',
                    language: const Locale('en'),
                    langRef: const Locale('en'),
                    referenceIncluded: false,
                    topicPreferred: false,
                    canon: Canon.protestant,
                    fontType: FontType.Serif),
                created: LocalDate(2024, 1, 1),
                modified: 3000,
                verses: [], // Publisher removed the verse
              ));
      when(() => mockUndoBloc.add(any())).thenReturn(null);

      final result = await service.smartSync(10);

      expect(result.deleted, 1);

      // Verify undo stores ORIGINAL verse (deleted: false), not deleted state
      verify(() => mockUndoBloc.add(any(
          that: predicate<UndoAdded>((event) {
            final verseUndo = event.undos.firstWhere(
              (u) =>
                  u.action == EntityAction.update &&
                  u.entities.isNotEmpty &&
                  u.entities.first is VerseEntity,
              orElse: () => throw StateError('No verse undo found'),
            );
            final verse = verseUndo.entities.first as VerseEntity;
            return verse.id == 200 &&
                verse.deleted == false &&
                verse.passage == 'This verse was removed by publisher';
          })))).called(1);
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

      mockBlocState(tags: [testTag]);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {
                '1': {'modified': 3000}
              });

      final result = await service.hasUpdates(10);

      expect(result, true);
    });

    test('returns false when local is up to date', () async {
      final testTag = buildTestTag();

      mockBlocState(tags: [testTag]);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {
                '1': {'modified': 2000}
              });

      final result = await service.hasUpdates(10);

      expect(result, false);
    });

    test('returns false when collection was deleted', () async {
      final testTag = buildTestTag();

      mockBlocState(tags: [testTag]);
      when(() => mockCollectionService.getMetadata([1]))
          .thenAnswer((_) async => {}); // Empty response = deleted

      final result = await service.hasUpdates(10);

      expect(result, false);
    });

    test('parses nested metadata response correctly', () async {
      final testTag = buildTestTag();

      mockBlocState(tags: [testTag]);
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

      mockBlocState(tags: [testTag], verses: testVerses);

      await service.unsubscribe(10, keepVerses: true);

      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].originId == null &&
              event.entities[0].originRefreshed == null &&
              event.persist == true)))).called(1);
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].originId == null &&
              event.entities[0].originRefreshed == null &&
              !event.entities[0].deleted &&
              event.persist == true)))).called(1);
    });

    test('soft-deletes verses when keepVerses = false', () async {
      final testTag = buildTestTag();
      final testVerses = buildTestVerses();

      mockBlocState(tags: [testTag], verses: testVerses);

      await service.unsubscribe(10, keepVerses: false);

      verify(() => mockTagsBloc.add(any(
          that: predicate<EntitiesUpdated<TagEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 10 &&
              event.entities[0].deleted &&
              event.persist == true)))).called(1);
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].deleted &&
              event.persist == true)))).called(1);
    });
  });

  group('getSubscriptions()', () {
    test('returns only tags with originId', () {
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

      mockBlocState(tags: allTags);

      final result = service.getSubscriptions();

      expect(result.length, 2);
      expect(result.every((t) => t.isFromSubscription), true);
    });

    test('excludes deleted subscriptions', () {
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

      mockBlocState(tags: allTags);

      final result = service.getSubscriptions();

      expect(result.length, 1);
      expect(result[0].id, 10);
    });
  });

  group('isSubscribed()', () {
    test('returns true when subscribed to deck', () {
      final tags = [
        TagEntity('Subscription',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 1),
      ];

      mockBlocState(tags: tags);

      final result = service.isSubscribed(1);

      expect(result, true);
    });

    test('returns false when not subscribed', () {
      final tags = [
        TagEntity('Subscription',
            id: 10,
            accountId: 1,
            modified: 1000,
            modifiedBy: 123,
            originId: 2),
      ];

      mockBlocState(tags: tags);

      final result = service.isSubscribed(1);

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

    test('edited verse is preserved during smartSync', () async {
      // Setup: subscription verse with originRefreshed != null (publisher controlled)
      final verse = VerseEntity('John 3:16', 'Original passage',
          id: 200,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 100,
          originRefreshed: 2000,
          tags: {10: 'Test Collection'});

      final tag = TagEntity('Test Collection',
          id: 10,
          accountId: 1,
          modified: 1000,
          modifiedBy: 123,
          originId: 1,
          originRefreshed: 2000);

      // Step 1: User edits the verse (simulates home_navigator calling onUserEdit)
      await service.onUserEdit(verse);

      // Verify originRefreshed was set to null
      verify(() => mockVersesBloc.add(any(
          that: predicate<EntitiesUpdated<VerseEntity>>((event) =>
              event.entities.length == 1 &&
              event.entities[0].id == 200 &&
              event.entities[0].originRefreshed == null)))).called(1);

      // Step 2: Create customized verse state (originRefreshed = null)
      final customizedVerse = verse.copyWith(
        passage: 'User edited passage',
        nullValues: ['originRefreshed'],
      );

      // Setup mock state with customized verse
      mockBlocState(tags: [tag], verses: [customizedVerse]);

      // Publisher has updates
      when(() => mockCollectionService.fetchCollection(1))
          .thenAnswer((_) async => Collection(
                1,
                'test-collection',
                'Test Collection',
                description: 'Test',
                publisher: Publisher(1, 'Publisher',
                    language: const Locale('en'),
                    langRef: const Locale('en'),
                    referenceIncluded: false,
                    topicPreferred: false,
                    canon: Canon.protestant,
                    fontType: FontType.Serif),
                created: LocalDate(2024, 1, 1),
                modified: 5000, // Publisher updated
                verses: [
                  Verse.fromEntity(
                    VerseEntity('John 3:16', 'Publisher updated passage',
                        id: 100, accountId: 0, modified: 5000),
                    rank: 1,
                  ),
                ],
              ));

      // Step 3: Smart sync should preserve user's edit
      final result = await service.smartSync(10);

      expect(result.preserved, 1); // User edit preserved, not overwritten
      expect(result.updated, 0); // No updates since verse is customized
    });
  });
}
