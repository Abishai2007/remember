import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/verse.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

void main() {
  late MockSettings settings;

  setUp(() {
    settings = MockSettings();
    when(() => settings.deviceId).thenReturn(1);
    I.registerSingleton<Settings>(settings);
  });

  tearDown(() => I.reset());

  Verse verse({
    required int id,
    String reference = 'Ref',
    String passage = 'Text',
    LocalDate? due,
    int? rank,
    int level = 0,
    String? topic,
  }) =>
      Verse(reference, passage,
          id: id, due: due, rank: rank, level: level, topic: topic);

  group('DATE_ASC', () {
    test('sorts by due date ascending', () {
      final today = DateService().today;
      final a = verse(id: 1, due: today);
      final b = verse(id: 2, due: today + 3);
      final cmp = VerseUtil.compare(VerseOrder.DATE_ASC);
      expect(cmp(a, b), lessThan(0));
    });

    test('null dues sort by oldest ID first', () {
      final a = verse(id: 1);
      final b = verse(id: 2);
      final cmp = VerseUtil.compare(VerseOrder.DATE_ASC);
      expect(cmp(a, b), lessThan(0));
    });
  });

  group('DATE_DESC', () {
    test('sorts by due date descending', () {
      final today = DateService().today;
      final a = verse(id: 1, due: today);
      final b = verse(id: 2, due: today + 3);
      final cmp = VerseUtil.compare(VerseOrder.DATE_DESC);
      expect(cmp(a, b), greaterThan(0));
    });

    test('null dues sort by newest ID first', () {
      final a = verse(id: 1);
      final b = verse(id: 2);
      final cmp = VerseUtil.compare(VerseOrder.DATE_DESC);
      expect(cmp(a, b), greaterThan(0));
    });
  });

  group('CANON_DESC', () {
    test('reverses canonical order', () {
      final a = verse(id: 1, rank: 1001001); // Genesis 1:1
      final b = verse(id: 2, rank: 66022021); // Revelation 22:21
      final ascCmp = VerseUtil.compare(VerseOrder.CANON_ASC);
      final descCmp = VerseUtil.compare(VerseOrder.CANON_DESC);
      expect(ascCmp(a, b), lessThan(0));
      expect(descCmp(a, b), greaterThan(0));
    });
  });

  group('LEVEL_DESC', () {
    test('reverses level order', () {
      final a = verse(id: 1, level: 1);
      final b = verse(id: 2, level: 5);
      final ascCmp = VerseUtil.compare(VerseOrder.LEVEL_ASC);
      final descCmp = VerseUtil.compare(VerseOrder.LEVEL_DESC);
      expect(ascCmp(a, b), lessThan(0));
      expect(descCmp(a, b), greaterThan(0));
    });
  });

  group('ALPHABET_DESC', () {
    test('reverses alphabetical order', () {
      final a = verse(id: 1, reference: 'Acts 1:1');
      final b = verse(id: 2, reference: 'Zephaniah 1:1');
      final ascCmp = VerseUtil.compare(VerseOrder.ALPHABET_ASC);
      final descCmp = VerseUtil.compare(VerseOrder.ALPHABET_DESC);
      expect(ascCmp(a, b), lessThan(0));
      expect(descCmp(a, b), greaterThan(0));
    });
  });

  group('DESC tiebreakers use DESC direction', () {
    test('CANON_DESC ties break by ALPHABET_DESC', () {
      // Same rank → tiebreaker is ALPHABET_DESC
      final a = verse(id: 1, rank: 1001001, reference: 'Genesis 1:1a');
      final b = verse(id: 2, rank: 1001001, reference: 'Genesis 1:1b');
      final cmp = VerseUtil.compare(VerseOrder.CANON_DESC);
      // ALPHABET_DESC: 'b' before 'a' → b < a
      expect(cmp(a, b), greaterThan(0));
    });

    test('LEVEL_DESC ties break by DATE_DESC', () {
      final today = DateService().today;
      // Same level → tiebreaker is DATE_DESC
      final a = verse(id: 1, level: 3, due: today);
      final b = verse(id: 2, level: 3, due: today + 5);
      final cmp = VerseUtil.compare(VerseOrder.LEVEL_DESC);
      // DATE_DESC: later date first → b before a
      expect(cmp(a, b), greaterThan(0));
    });
  });
}
