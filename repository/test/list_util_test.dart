import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

final I = GetIt.instance;

void main() {
  late MockSettings mockSettings;

  setUpAll(() {
    mockSettings = MockSettings();
    when(() => mockSettings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(mockSettings);
  });

  tearDownAll(() => I.reset());

  Entity _entity({required int id, bool deleted = false}) =>
      Entity(id: id, modified: 0, modifiedBy: 0, deleted: deleted);

  group('ListUtil.update', () {
    test('updates existing items', () {
      final original = [_entity(id: 1), _entity(id: 2), _entity(id: 3)];
      final updated = [_entity(id: 2)]; // update item 2

      final result =
          ListUtil.update<Entity>((original: original, updated: updated));
      expect(result.length, 3);
    });

    test('removes deleted items', () {
      final original = [_entity(id: 1), _entity(id: 2), _entity(id: 3)];
      final updated = [_entity(id: 2, deleted: true)];

      final result =
          ListUtil.update<Entity>((original: original, updated: updated));
      expect(result.length, 2);
      expect(result.any((e) => e.id == 2), isFalse);
    });

    test('adds new items not in original', () {
      final original = [_entity(id: 1), _entity(id: 2)];
      final updated = [_entity(id: 3), _entity(id: 4)];

      final result =
          ListUtil.update<Entity>((original: original, updated: updated));
      expect(result.length, 4);
      expect(result.map((e) => e.id), containsAll([1, 2, 3, 4]));
    });

    test('does not add new deleted items', () {
      final original = [_entity(id: 1)];
      final updated = [_entity(id: 2, deleted: true)];

      final result =
          ListUtil.update<Entity>((original: original, updated: updated));
      expect(result.length, 1);
      expect(result.first.id, 1);
    });

    test('mix of updates, deletions, and new items — mergeScores scenario', () {
      // Simulates mergeScores: delete old scores, add new totals + anchors
      final original = [
        _entity(id: 1), // old score → will be deleted
        _entity(id: 2), // old score → will be deleted
        _entity(id: 3), // recent score → kept
        _entity(id: 4), // recent score → kept
      ];
      final updated = [
        _entity(id: 1, deleted: true), // delete old
        _entity(id: 2, deleted: true), // delete old
        _entity(id: 10), // new vkeyTotal
        _entity(id: 11), // new vkeyTotal
        _entity(id: 20), // new days anchor
        _entity(id: 21), // new talents anchor
      ];

      final result =
          ListUtil.update<Entity>((original: original, updated: updated));
      // 2 originals kept + 4 new items = 6
      expect(result.length, 6);
      expect(result.map((e) => e.id), containsAll([3, 4, 10, 11, 20, 21]));
      expect(result.any((e) => e.id == 1), isFalse);
      expect(result.any((e) => e.id == 2), isFalse);
    });
  });
}
