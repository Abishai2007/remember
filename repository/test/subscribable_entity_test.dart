import 'package:flutter_test/flutter_test.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class MockSettings extends Mock implements Settings {}

class MockBinaryReader extends Mock implements BinaryReader {}

void main() {
  group('Subscribable Entities', () {
    late Settings mockSettings;

    setUp(() {
      mockSettings = MockSettings();
      when(() => mockSettings.deviceId).thenReturn(123);
      I.registerSingleton<Settings>(mockSettings);
    });

    tearDown(() {
      I.reset();
    });
    group('TagEntity with subscription fields', () {
      test('creates TagEntity with subscription fields', () {
        final tag = TagEntity(
          'Test Collection',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 999,
          originRefreshed: 2000,
        );

        expect(tag.text, 'Test Collection');
        expect(tag.originId, 999);
        expect(tag.originRefreshed, 2000);
        expect(tag.isFromSubscription, true);
        expect(tag.isSubscriptionControlled, true);
      });

      test('creates TagEntity without subscription (normal tag)', () {
        final tag = TagEntity(
          'Regular Tag',
          id: 1,
          modified: 1000,
          accountId: 100,
        );

        expect(tag.originId, null);
        expect(tag.originRefreshed, null);
        expect(tag.isFromSubscription, false);
        expect(tag.isSubscriptionControlled, false);
      });

      test('copyWith sets originRefreshed to null when user customizes', () {
        final subscribedTag = TagEntity(
          'Subscribed',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 999,
          originRefreshed: 2000,
        );

        // User customizes - mark as no longer controlled
        final customizedTag = subscribedTag.copyWith(
          nullValues: ['originRefreshed'],
        );

        expect(customizedTag.originId, 999); // Still subscribed
        expect(customizedTag.originRefreshed, null); // But customized
        expect(customizedTag.isFromSubscription, true);
        expect(customizedTag.isSubscriptionControlled, false); // No longer controlled
      });

      test('toJson includes subscription fields', () {
        final tag = TagEntity(
          'Test',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 999,
          originRefreshed: 2000,
        );

        final json = tag.toJson();
        expect(json['origin'], 999);
        expect(json['origin_refreshed'], 2000);
      });

      test('fromJson parses subscription fields', () {
        final json = {
          'id': 1,
          'text': 'Test',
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
        expect(tag.originId, 999);
        expect(tag.originRefreshed, 2000);
        expect(tag.isFromSubscription, true);
        expect(tag.isSubscriptionControlled, true);
      });

      test('fromJson handles missing subscription fields (backward compatibility)', () {
        final json = {
          'id': 1,
          'text': 'Test',
          'included': true,
          'published': false,
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
        };

        final tag = TagEntity.fromJson(json);
        expect(tag.originId, null);
        expect(tag.originRefreshed, null);
        expect(tag.isFromSubscription, false);
        expect(tag.isSubscriptionControlled, false);
      });
    });

    group('VerseEntity with subscription fields and wordCount', () {
      test('creates VerseEntity with subscription fields and wordCount', () {
        final verse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 888,
          originRefreshed: 2000,
          wordCount: 25,
        );

        expect(verse.reference, 'John 3:16');
        expect(verse.originId, 888);
        expect(verse.originRefreshed, 2000);
        expect(verse.wordCount, 25);
        expect(verse.isFromSubscription, true);
        expect(verse.isSubscriptionControlled, true);
      });

      test('creates VerseEntity without subscription (normal verse)', () {
        final verse = VerseEntity(
          'Romans 8:28',
          'And we know that in all things...',
          id: 1,
          modified: 1000,
          accountId: 100,
        );

        expect(verse.originId, null);
        expect(verse.originRefreshed, null);
        expect(verse.wordCount, 0); // Default value
        expect(verse.isFromSubscription, false);
        expect(verse.isSubscriptionControlled, false);
      });

      test('copyWith updates wordCount and subscription fields', () {
        final verse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 888,
          originRefreshed: 2000,
          wordCount: 20,
        );

        final updated = verse.copyWith(
          wordCount: 25,
          originRefreshed: 3000,
        );

        expect(updated.wordCount, 25);
        expect(updated.originRefreshed, 3000);
        expect(updated.originId, 888); // Preserved
      });

      test('copyWith marks verse as customized (nullifies originRefreshed)', () {
        final subscribedVerse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 888,
          originRefreshed: 2000,
          wordCount: 25,
        );

        // User edits passage - mark as customized
        final customized = subscribedVerse.copyWith(
          passage: 'Custom translation...',
          nullValues: ['originRefreshed'],
        );

        expect(customized.originId, 888); // Still linked to origin
        expect(customized.originRefreshed, null); // But customized
        expect(customized.isFromSubscription, true);
        expect(customized.isSubscriptionControlled, false); // Won't be overwritten by sync
        expect(customized.passage, 'Custom translation...');
      });

      test('toJson includes wordCount and subscription fields', () {
        final verse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          id: 1,
          modified: 1000,
          accountId: 100,
          originId: 888,
          originRefreshed: 2000,
          wordCount: 25,
        );

        final json = verse.toJson();
        expect(json['word_count'], 25);
        expect(json['origin'], 888);
        expect(json['origin_refreshed'], 2000);
      });

      test('fromJson parses wordCount and subscription fields', () {
        final json = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'For God so loved the world...',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          'word_count': 25,
          'origin': 888,
          'origin_refreshed': 2000,
        };

        final verse = VerseEntity.fromJson(json);
        expect(verse.wordCount, 25);
        expect(verse.originId, 888);
        expect(verse.originRefreshed, 2000);
        expect(verse.isFromSubscription, true);
        expect(verse.isSubscriptionControlled, true);
      });

      test('fromJson handles missing wordCount (defaults to 0)', () {
        final json = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'For God so loved the world...',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
        };

        final verse = VerseEntity.fromJson(json);
        expect(verse.wordCount, 0); // Safe fallback
        expect(verse.originId, null);
        expect(verse.originRefreshed, null);
      });

      test('fromJson handles null wordCount from backend', () {
        final json = {
          'id': 1,
          'reference': 'John 3:16',
          'passage': 'For God so loved the world...',
          'account': 100,
          'modified': 1000,
          'modified_by': '123',
          'deleted': false,
          'word_count': null, // Backend might send null during transition
        };

        final verse = VerseEntity.fromJson(json);
        expect(verse.wordCount, 0); // Safe fallback via ?? 0
      });
    });

    group('Smart sync scenarios', () {
      test('identifies verses that should be auto-updated', () {
        final verse = VerseEntity(
          'John 3:16',
          'For God so loved the world...',
          originId: 888,
          originRefreshed: 2000, // Not null = publisher controls
        );

        expect(verse.isSubscriptionControlled, true);
        // This verse SHOULD be updated during smart sync
      });

      test('identifies verses that should be preserved (user customized)', () {
        final verse = VerseEntity(
          'John 3:16',
          'My custom translation...',
          originId: 888,
          originRefreshed: null, // Null = user customized
        );

        expect(verse.isFromSubscription, true); // Still linked to origin
        expect(verse.isSubscriptionControlled, false); // But customized
        // This verse should NOT be updated during smart sync
      });

      test('identifies non-subscription verses', () {
        final verse = VerseEntity(
          'John 3:16',
          'Regular verse',
          originId: null, // Not from subscription
        );

        expect(verse.isFromSubscription, false);
        expect(verse.isSubscriptionControlled, false);
        // This verse is completely independent
      });
    });

    group('Hive migration compatibility', () {
      test('TagEntityAdapter.read() handles old Hive binary data (7 fields) without subscription fields', () {
        // Create mock BinaryReader that returns old Tag format
        // Old format: 7 fields (no fields 41, 42 for subscription)
        final mockReader = MockBinaryReader();

        // Setup sequences for readByte() and read() calls
        // readByte() is called: once for numFields, then once per field for field number
        final byteSequence = [
          7,    // numOfFields (old format before subscription)
          0,    // field id
          1,    // field modified
          2,    // field deleted
          3,    // field text
          4,    // field included
          6,    // field published
          12,   // field accountId
        ];
        var byteIndex = 0;

        // read() is called once per field for the field value
        final readSequence = [
          1,          // id value
          1000,       // modified value
          false,      // deleted value
          'Old Tag',  // text value
          true,       // included value
          false,      // published value
          100,        // accountId value
        ];
        var readIndex = 0;

        when(() => mockReader.readByte())
            .thenAnswer((_) => byteSequence[byteIndex++]);
        when(() => mockReader.read())
            .thenAnswer((_) => readSequence[readIndex++]);

        // Call the ACTUAL TagEntityAdapter.read() method
        final adapter = TagEntityAdapter();
        final tag = adapter.read(mockReader);

        // Verify old fields read correctly
        expect(tag.id, 1, reason: 'id should be read from old data');
        expect(tag.text, 'Old Tag', reason: 'text should be read from old data');
        expect(tag.included, true, reason: 'included should be read from old data');
        expect(tag.published, false, reason: 'published should be read from old data');
        expect(tag.accountId, 100, reason: 'accountId should be read from old data');
        expect(tag.modified, 1000, reason: 'modified should be read from old data');
        expect(tag.deleted, false, reason: 'deleted should be read from old data');

        // Verify new subscription fields default to null (not in old data)
        expect(tag.originId, null,
            reason: 'originId should be null when field 41 missing from old data');
        expect(tag.originRefreshed, null,
            reason: 'originRefreshed should be null when field 42 missing from old data');

        // Verify getters work correctly with null subscription fields
        expect(tag.isFromSubscription, false,
            reason: 'Old tags without originId are not subscriptions');
        expect(tag.isSubscriptionControlled, false,
            reason: 'Old tags without originRefreshed are not controlled');
      });

      test('VerseEntityAdapter.read() handles old Hive binary data (14 fields) without wordCount and subscription', () {
        // Create mock BinaryReader that returns old Verse format
        // Old format: 14 fields (no fields 17, 41, 42)
        final mockReader = MockBinaryReader();

        // Setup sequences
        // Old Verse had 14 fields: 0-12, 16 (before wordCount=17 and subscription=41,42 were added)
        final byteSequence = [
          14,   // numOfFields (old format)
          0,    // field id
          1,    // field modified
          2,    // field deleted
          3,    // field reference
          4,    // field passage
          5,    // field source
          6,    // field topic
          7,    // field image
          8,    // field commit
          9,    // field review
          10,   // field level
          11,   // field tags
          12,   // field accountId
          16,   // field shared
        ];
        var byteIndex = 0;

        final readSequence = [
          1,                              // id value
          1000,                           // modified value
          false,                          // deleted value
          'John 3:16',                    // reference value
          'For God so loved the world',   // passage value
          'NIV',                          // source value
          null,                           // topic value (nullable, was null)
          null,                           // image value (nullable, was null)
          null,                           // commit value (nullable, was null)
          null,                           // review value (nullable, was null)
          5,                              // level value
          <int, String?>{1: null, 2: null}, // tags value
          100,                            // accountId value
          null,                           // shared value (nullable, was null)
        ];
        var readIndex = 0;

        when(() => mockReader.readByte())
            .thenAnswer((_) => byteSequence[byteIndex++]);
        when(() => mockReader.read())
            .thenAnswer((_) => readSequence[readIndex++]);

        // Call the ACTUAL VerseEntityAdapter.read() method
        final adapter = VerseEntityAdapter();
        final verse = adapter.read(mockReader);

        // Verify old fields read correctly
        expect(verse.id, 1);
        expect(verse.reference, 'John 3:16');
        expect(verse.passage, 'For God so loved the world');
        expect(verse.source, 'NIV');
        expect(verse.level, 5);
        expect(verse.tags, {1: null, 2: null});
        expect(verse.accountId, 100);
        expect(verse.shared, null);

        // Verify new fields default correctly when missing from old data
        expect(verse.wordCount, 0,
            reason: 'wordCount should default to 0 when field 17 missing from old data');
        expect(verse.originId, null,
            reason: 'originId should be null when field 41 missing from old data');
        expect(verse.originRefreshed, null,
            reason: 'originRefreshed should be null when field 42 missing from old data');

        // Verify getters work correctly
        expect(verse.isFromSubscription, false);
        expect(verse.isSubscriptionControlled, false);
      });
    });
  });
}
