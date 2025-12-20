import 'package:flutter_test/flutter_test.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import 'package:mocktail/mocktail.dart';

class MockSettings extends Mock implements Settings {}

void main() {
  group('Subscription field sync - Issue #13', () {
    late Settings mockSettings;

    setUp(() {
      mockSettings = MockSettings();
      when(() => mockSettings.deviceId).thenReturn(123);
      I.registerSingleton<Settings>(mockSettings);
    });

    tearDown(() {
      I.reset();
    });

    group('TagEntity bidirectional sync', () {
      test('toJson includes subscription fields (send to backend)', () {
        final tag = TagEntity(
          'Test Collection',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 999,
          originRefreshed: 2000,
        );

        final json = tag.toJson();

        // Verify subscription fields are present in JSON for backend sync
        expect(json['origin'], 999, reason: 'originId should be serialized as "origin"');
        expect(json['origin_refreshed'], 2000, reason: 'originRefreshed should be serialized');

        // Verify other fields are also present (sanity check)
        expect(json['id'], 1);
        expect(json['text'], 'Test Collection');
        expect(json['account'], 100);
      });

      test('fromJson parses subscription fields (receive from backend)', () {
        final json = {
          'id': 1,
          'text': 'Test Collection',
          'included': true,
          'published': false,
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          'origin': 999,
          'origin_refreshed': 2000,
        };

        final tag = TagEntity.fromJson(json);

        // Verify subscription fields parsed correctly
        expect(tag.originId, 999, reason: '"origin" should be parsed as originId');
        expect(tag.originRefreshed, 2000, reason: '"origin_refreshed" should be parsed');
        expect(tag.isFromSubscription, true);
        expect(tag.isSubscriptionControlled, true);
      });

      test('roundtrip: toJson → fromJson preserves subscription fields', () {
        final originalTag = TagEntity(
          'Roundtrip Test',
          id: 42,
          modified: 5000,
          accountId: 200,
          modifiedBy: 123,
          deleted: false,
          published: false,
          originId: 888,
          originRefreshed: 3000,
        );

        // Simulate HTTP sync: serialize → deserialize
        final json = originalTag.toJson();
        // Add published field for fromJson (backend would include it)
        json['published'] = originalTag.published;
        final parsedTag = TagEntity.fromJson(json);

        // Verify subscription fields preserved
        expect(parsedTag.originId, originalTag.originId);
        expect(parsedTag.originRefreshed, originalTag.originRefreshed);
        expect(parsedTag.isFromSubscription, originalTag.isFromSubscription);
        expect(parsedTag.isSubscriptionControlled, originalTag.isSubscriptionControlled);
      });
    });

    group('VerseEntity bidirectional sync', () {
      test('toJson includes subscription fields (send to backend)', () {
        final verse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 888,
          originRefreshed: 2000,
        );

        final json = verse.toJson();

        // Verify subscription fields present
        expect(json['origin'], 888);
        expect(json['origin_refreshed'], 2000);

        // Verify verse fields are also present
        expect(json['reference'], 'John 3:16');
        expect(json['passage'], 'For God so loved the world...');
      });

      test('fromJson parses subscription fields (receive from backend)', () {
        final json = {
          'id': 1,
          'reference': 'Romans 8:28',
          'passage': 'And we know that in all things...',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          'origin': 888,
          'origin_refreshed': 2000,
        };

        final verse = VerseEntity.fromJson(json);

        expect(verse.originId, 888);
        expect(verse.originRefreshed, 2000);
        expect(verse.isFromSubscription, true);
        expect(verse.isSubscriptionControlled, true);
      });

      test('roundtrip: toJson → fromJson preserves subscription fields', () {
        final originalVerse = VerseEntity(
          'Psalm 23:1',
          'The Lord is my shepherd',
          id: 42,
          modified: 5000,
          accountId: 200,
          modifiedBy: 123,
          deleted: false,
          originId: 777,
          originRefreshed: 4000,
        );

        final json = originalVerse.toJson();
        final parsedVerse = VerseEntity.fromJson(json);

        expect(parsedVerse.originId, originalVerse.originId);
        expect(parsedVerse.originRefreshed, originalVerse.originRefreshed);
      });
    });

    group('User customization sync (originRefreshed = null)', () {
      test('TagEntity with originRefreshed=null serializes correctly', () {
        final customizedTag = TagEntity(
          'Customized Collection',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 999, // Still linked to origin
          originRefreshed: null, // User customized
        );

        final json = customizedTag.toJson();

        expect(json['origin'], 999, reason: 'originId should still be present');
        expect(json['origin_refreshed'], null, reason: 'null should be sent to backend');

        // Verify control flag behavior
        expect(customizedTag.isFromSubscription, true, reason: 'Still a subscription (has originId)');
        expect(customizedTag.isSubscriptionControlled, false, reason: 'Not controlled (null originRefreshed)');
      });

      test('VerseEntity with originRefreshed=null serializes correctly', () {
        final customizedVerse = VerseEntity(
          'John 3:16',
          'My custom translation...',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 888,
          originRefreshed: null, // User customized
        );

        final json = customizedVerse.toJson();

        expect(json['origin'], 888);
        expect(json['origin_refreshed'], null);
        expect(customizedVerse.isSubscriptionControlled, false);
      });

      test('fromJson correctly handles explicit null originRefreshed', () {
        final json = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'Custom translation',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          'origin': 888,
          'origin_refreshed': null, // Explicit null from backend
        };

        final verse = VerseEntity.fromJson(json);

        expect(verse.originId, 888);
        expect(verse.originRefreshed, null);
        expect(verse.isFromSubscription, true);
        expect(verse.isSubscriptionControlled, false,
            reason: 'null originRefreshed means user customized, should not auto-update');
      });

      test('copyWith nullValues pattern syncs correctly', () {
        final subscribedVerse = VerseEntity(
          'John 3:16',
          'Original passage',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 888,
          originRefreshed: 2000,
        );

        // User edits passage → nullify originRefreshed
        final customized = subscribedVerse.copyWith(
          passage: 'Custom translation',
          nullValues: ['originRefreshed'],
        );

        // Serialize to verify backend receives null
        final json = customized.toJson();

        expect(json['origin_refreshed'], null);
        expect(customized.isSubscriptionControlled, false);

        // Roundtrip to verify backend can send it back
        final received = VerseEntity.fromJson(json);
        expect(received.originRefreshed, null);
        expect(received.isSubscriptionControlled, false);
      });
    });

    group('Backward compatibility', () {
      test('TagEntity without subscription fields (old data)', () {
        final json = {
          'id': 1,
          'text': 'Old Tag',
          'included': true,
          'published': false,
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          // No origin or origin_refreshed fields
        };

        final tag = TagEntity.fromJson(json);

        expect(tag.originId, null);
        expect(tag.originRefreshed, null);
        expect(tag.isFromSubscription, false);
        expect(tag.isSubscriptionControlled, false);
      });

      test('VerseEntity without subscription fields (old data)', () {
        final json = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'For God so loved the world',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          // No origin or origin_refreshed
        };

        final verse = VerseEntity.fromJson(json);

        expect(verse.originId, null);
        expect(verse.originRefreshed, null);
        expect(verse.isFromSubscription, false);
        expect(verse.isSubscriptionControlled, false);
      });

      test('Non-subscribed entities serialize without subscription fields', () {
        final normalTag = TagEntity(
          'Regular Tag',
          id: 1,
          modified: 1000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          // No originId or originRefreshed
        );

        final json = normalTag.toJson();

        expect(json['origin'], null);
        expect(json['origin_refreshed'], null);
      });
    });

    group('Conflict resolution preserves subscription metadata', () {
      test('Last-write-wins preserves remote subscription fields', () {
        // Scenario: Local entity modified=1000, Remote entity modified=2000
        // Remote should win and overwrite local, preserving subscription metadata

        final localVerse = VerseEntity(
          'John 3:16',
          'Local passage',
          id: 1,
          modified: 1000, // Older
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 888,
          originRefreshed: 1500,
        );

        // Remote has newer modified timestamp and different originRefreshed
        final remoteJson = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'Remote passage (updated by publisher)',
          'account': 100,
          'modified': 2000, // Newer
          'modified_by': '123',
          'deleted': false,
          'origin': 888,
          'origin_refreshed': 1900, // Updated by smart sync
        };

        final remoteVerse = VerseEntity.fromJson(remoteJson);

        // In replication, we'd check: localVerse.modified < remoteVerse.modified
        expect(localVerse.modified < remoteVerse.modified, true,
            reason: 'Remote is newer, should overwrite local');

        // After overwrite, local gets remote's subscription fields
        expect(remoteVerse.originId, 888);
        expect(remoteVerse.originRefreshed, 1900);
        expect(remoteVerse.passage, 'Remote passage (updated by publisher)');
        expect(remoteVerse.isSubscriptionControlled, true);
      });

      test('Local customization (null originRefreshed) syncs to backend', () {
        // User customizes locally → originRefreshed = null → syncs to backend
        final customizedLocal = VerseEntity(
          'John 3:16',
          'My custom translation',
          id: 1,
          modified: 2000,
          accountId: 100,
          modifiedBy: 123,
          deleted: false,
          originId: 888,
          originRefreshed: null, // User customized
        );

        // Simulate send to backend
        final json = customizedLocal.toJson();
        expect(json['origin_refreshed'], null);

        // Backend receives it, stores null
        // Later, when fetched back by another device or after local data loss
        final receivedFromBackend = VerseEntity.fromJson(json);

        expect(receivedFromBackend.originRefreshed, null);
        expect(receivedFromBackend.isSubscriptionControlled, false,
            reason: 'Customization flag preserved across sync');
      });

      test('Remote can re-establish control by setting originRefreshed', () {
        // If backend explicitly sets originRefreshed (e.g., user clicks "reset to publisher version")
        final remoteJson = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'Publisher version restored',
          'account': 100,
          'modified': 3000,
          'modified_by': '123',
          'deleted': false,
          'origin': 888,
          'origin_refreshed': 2900, // Backend re-establishes control
        };

        final verse = VerseEntity.fromJson(remoteJson);

        expect(verse.originRefreshed, 2900);
        expect(verse.isSubscriptionControlled, true,
            reason: 'Control can be restored by setting originRefreshed');
      });
    });

    group('Smart sync scenarios', () {
      test('identifies publisher-controlled verses for auto-update', () {
        final controlledVerse = VerseEntity(
          'Romans 8:28',
          'Publisher passage',
          originId: 888,
          originRefreshed: 2000, // Not null = controlled
        );

        expect(controlledVerse.isSubscriptionControlled, true,
            reason: 'Should be auto-updated during smart sync');
      });

      test('identifies user-customized verses to preserve', () {
        final customizedVerse = VerseEntity(
          'Romans 8:28',
          'My custom passage',
          originId: 888,
          originRefreshed: null, // Null = customized
        );

        expect(customizedVerse.isFromSubscription, true,
            reason: 'Still linked to subscription');
        expect(customizedVerse.isSubscriptionControlled, false,
            reason: 'Should be preserved during smart sync, not overwritten');
      });

      test('non-subscription verses are independent', () {
        final regularVerse = VerseEntity(
          'Psalm 23:1',
          'Regular verse',
          originId: null,
        );

        expect(regularVerse.isFromSubscription, false);
        expect(regularVerse.isSubscriptionControlled, false,
            reason: 'Not part of any subscription');
      });
    });
  });
}
