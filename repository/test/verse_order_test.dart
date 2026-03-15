import 'package:flutter_test/flutter_test.dart';
import 'package:repository/repository.dart';

void main() {
  group('VerseOrderX.base', () {
    test('groups ASC and DESC variants under the same base', () {
      // base drives dialog selection matching — ASC and DESC of the
      // same attribute must return the same base string
      expect(VerseOrder.DATE_ASC.base, VerseOrder.DATE_DESC.base);
      expect(VerseOrder.CANON_ASC.base, VerseOrder.CANON_DESC.base);
      expect(VerseOrder.LEVEL_ASC.base, VerseOrder.LEVEL_DESC.base);
    });

    test('RANDOM has its own base', () {
      // RANDOM must not match any ASC/DESC pair
      final ascBases =
          VerseOrder.values.where((v) => v.isAscending).map((v) => v.base);
      expect(ascBases, isNot(contains(VerseOrder.RANDOM.base)));
    });
  });

  group('VerseOrderX.toggled', () {
    test('every value round-trips through double toggle', () {
      for (final order in VerseOrder.values) {
        expect(order.toggled.toggled, order,
            reason: '${order.name} should round-trip');
      }
    });

    test('toggled value has the same base', () {
      for (final order in VerseOrder.values) {
        expect(order.toggled.base, order.base,
            reason: '${order.name}.toggled should stay in same base group');
      }
    });
  });

  group('VerseOrderX.defaultFor', () {
    test('returns an ASC variant for each dialog base', () {
      for (final base in ['ALPHABET', 'CANON', 'TOPIC', 'DATE', 'LEVEL']) {
        final result = VerseOrderX.defaultFor(base);
        expect(result.isAscending, true, reason: '$base should default to ASC');
        expect(result.base, base);
      }
    });

    test('returns RANDOM for RANDOM base', () {
      expect(VerseOrderX.defaultFor('RANDOM'), VerseOrder.RANDOM);
    });

    test('falls back to CANON_ASC for unknown base', () {
      expect(VerseOrderX.defaultFor('NONEXISTENT'), VerseOrder.CANON_ASC);
    });
  });
}
