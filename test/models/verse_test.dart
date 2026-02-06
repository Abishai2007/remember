import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {
  @override
  int get deviceId => 1;
}

void main() {
  late MockSettings mockSettings;

  setUp(() {
    mockSettings = MockSettings();
    I.registerSingleton<Settings>(mockSettings);
  });

  tearDown(() => I.reset());

  group('Verse note field', () {
    test('creates Verse with note', () {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'This is an important verse about salvation',
      );

      expect(verse.note, 'This is an important verse about salvation');
      expect(verse.reference, 'John 3:16');
    });

    test('creates Verse with null note', () {
      final verse = Verse(
        'Romans 8:28',
        'And we know that in all things...',
      );

      expect(verse.note, null);
    });

    test('copyWith updates note', () {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'Original note',
      );

      final updated = verse.copyWith(note: 'Updated note');

      expect(updated.note, 'Updated note');
      expect(verse.note, 'Original note'); // Original unchanged
    });

    test('copyWith with nullValues removes note', () {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'This note will be removed',
      );

      final updated = verse.copyWith(nullValues: ['note']);

      expect(updated.note, null);
      expect(verse.note, 'This note will be removed'); // Original unchanged
    });

    test('toEntity preserves note field', () {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'Test note content',
      );

      final entity = verse.toEntity();

      expect(entity.note, 'Test note content');
      expect(entity.reference, 'John 3:16');
    });

    test('fromEntity copies note field', () {
      final entity = VerseEntity(
        'Romans 8:28',
        'And we know that in all things...',
        note: 'Entity note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final verse = Verse.fromEntity(entity);

      expect(verse.note, 'Entity note');
      expect(verse.reference, 'Romans 8:28');
    });

    test('props includes note for equality', () {
      final verse1 = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'Same note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final verse2 = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'Same note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final verse3 = Verse(
        'John 3:16',
        'For God so loved the world...',
        note: 'Different note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      // Verses with same note should be equal
      expect(verse1, equals(verse2));

      // Verses with different notes should not be equal
      expect(verse1, isNot(equals(verse3)));
    });
  });

  group('VerseEntity note field', () {
    test('creates VerseEntity with note', () {
      final entity = VerseEntity(
        'John 3:16',
        'For God so loved the world...',
        note: 'Entity note content',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      expect(entity.note, 'Entity note content');
    });

    test('toJson includes note field', () {
      final entity = VerseEntity(
        'John 3:16',
        'For God so loved the world...',
        note: 'JSON note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final json = entity.toJson();

      expect(json['note'], 'JSON note');
      expect(json['reference'], 'John 3:16');
    });

    test('fromJson parses note field', () {
      final json = {
        'id': 1,
        'reference': 'John 3:16',
        'passage': 'For God so loved the world...',
        'account': 100,
        'modified': 1000,
        'modified_by': '123',
        'deleted': false,
        'note': 'Parsed note from JSON',
      };

      final entity = VerseEntity.fromJson(json);

      expect(entity.note, 'Parsed note from JSON');
      expect(entity.reference, 'John 3:16');
    });

    test('fromJson handles missing note (backward compat)', () {
      final json = {
        'id': 1,
        'reference': 'John 3:16',
        'passage': 'For God so loved the world...',
        'account': 100,
        'modified': 1000,
        'modified_by': '123',
        'deleted': false,
        // note field is missing - should default to null
      };

      final entity = VerseEntity.fromJson(json);

      expect(entity.note, null);
      expect(entity.reference, 'John 3:16');
    });

    test('copyWith updates note field', () {
      final entity = VerseEntity(
        'John 3:16',
        'For God so loved the world...',
        note: 'Original note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final updated = entity.copyWith(note: 'Updated note');

      expect(updated.note, 'Updated note');
      expect(entity.note, 'Original note'); // Original unchanged
    });

    test('copyWith with nullValues removes note', () {
      final entity = VerseEntity(
        'John 3:16',
        'For God so loved the world...',
        note: 'Will be removed',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final updated = entity.copyWith(nullValues: ['note']);

      expect(updated.note, null);
    });

    test('toString includes note field', () {
      final entity = VerseEntity(
        'John 3:16',
        'For God so loved the world...',
        note: 'Test note',
        id: 1,
        modified: 1000,
        accountId: 100,
      );

      final string = entity.toString();

      expect(string, contains('note: Test note'));
    });
  });
}
