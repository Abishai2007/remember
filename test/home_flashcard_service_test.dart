import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/home_flashcard_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}

class MockTabBloc extends Mock implements TabBloc {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

Verse _verse(int id) => Verse('ref$id', 'passage$id', id: id);

void main() {
  setUpAll(() {
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
  });

  group('toFlashcardLoaded', () {
    late HomeFlashcardService service;
    late MockCurrentAccount currentAccount;

    setUp(() {
      service = HomeFlashcardService();
      service.setBlocSyncDelay(Duration.zero);

      currentAccount = MockCurrentAccount();
      when(() => currentAccount.id).thenReturn(1);
      when(() => currentAccount.inverseLimit).thenReturn(5);
      when(() => currentAccount.reviewBatch).thenReturn(0);
      I.registerSingleton<CurrentAccount>(currentAccount);
    });

    tearDown(() {
      I.unregister<CurrentAccount>();
    });

    test('KNOWN path shuffles all verses then batches, not positional window',
        () async {
      final verses = List.generate(10, (i) => _verse(i));
      final tabBloc = MockTabBloc();
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.DUE));
      I.registerSingleton<TabBloc>(tabBloc);

      final newBloc = MockOrderedVersesNewBloc();
      when(() => newBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.DATE_ASC, []));
      when(() => newBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesNewBloc>(newBloc);

      final dueBloc = MockOrderedVersesDueBloc();
      when(() => dueBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.DATE_ASC, []));
      when(() => dueBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesDueBloc>(dueBloc);

      final knownBloc = MockOrderedVersesKnownBloc();
      when(() => knownBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.LEVEL_ASC, verses));
      when(() => knownBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesKnownBloc>(knownBloc);

      when(() => currentAccount.inverseLimit).thenReturn(5);

      // Launch from verse at position 0. With batchWindow bug, the
      // "other" 4 slots would always be ids 1-4. With proper shuffle-then-batch
      // we expect to eventually see ids 5-9 among the companions.
      final allCompanionIds = <int>{};
      for (int run = 0; run < 30; run++) {
        final result =
            await service.toFlashcardLoaded(HomeFlashcardPath(id: 0));
        expect(result.box, VerseBox.KNOWN);
        expect(result.inverse, isTrue);
        expect(result.verses.length, 5);
        expect(result.verses[0].id, 0,
            reason: 'Selected verse must be first');
        // Collect companion ids (all except the selected verse)
        allCompanionIds
            .addAll(result.verses.skip(1).map((v) => v.id));
      }

      expect(allCompanionIds, containsAll([5, 6, 7, 8, 9]),
          reason: 'KNOWN path should randomly sample companions from ALL '
              'verses, not always the same positional window');

      I.unregister<TabBloc>();
      I.unregister<OrderedVersesNewBloc>();
      I.unregister<OrderedVersesDueBloc>();
      I.unregister<OrderedVersesKnownBloc>();
    });

    test('returns box null when verse disappears between lookups', () async {
      final verses = [_verse(1), _verse(2), _verse(3)];
      final tabBloc = MockTabBloc();
      when(() => tabBloc.state).thenReturn(const TabState(true, VerseBox.DUE));
      I.registerSingleton<TabBloc>(tabBloc);

      // BLoC returns verses that do NOT contain the requested id
      final dueBloc = MockOrderedVersesDueBloc();
      when(() => dueBloc.state)
          .thenReturn(OrderSuccess(VerseOrder.DATE_ASC, verses));
      when(() => dueBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesDueBloc>(dueBloc);

      final newBloc = MockOrderedVersesNewBloc();
      when(() => newBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.DATE_ASC, []));
      when(() => newBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesNewBloc>(newBloc);

      final knownBloc = MockOrderedVersesKnownBloc();
      when(() => knownBloc.state)
          .thenReturn(const OrderSuccess(VerseOrder.DATE_ASC, []));
      when(() => knownBloc.stream).thenAnswer((_) => NeverStream());
      I.registerSingleton<OrderedVersesKnownBloc>(knownBloc);

      // Verse 99 is not in any box, so findBoxOfVerse returns (null, []).
      // The guard should return a safe FlashcardLoaded with box: null.
      final result = await service.toFlashcardLoaded(HomeFlashcardPath(id: 99));
      expect(result.box, isNull);
      expect(result.index, 0);
      expect(result.inverse, isFalse);

      I.unregister<TabBloc>();
      I.unregister<OrderedVersesDueBloc>();
      I.unregister<OrderedVersesNewBloc>();
      I.unregister<OrderedVersesKnownBloc>();
    });
  });

  group('batchWindow', () {
    late List<Verse> verses;

    setUp(() {
      verses = List.generate(10, (i) => _verse(i));
    });

    test('skips batching when batchSize covers entire list', () {
      final (result, index) = HomeFlashcardService.batchWindow(verses, 3, 10);
      expect(identical(result, verses), isTrue,
          reason: 'should return the same list instance, not a copy');
      expect(index, 3);
    });

    test('selected verse is at returned index after windowing', () {
      final selected = 5;
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, selected, 4);
      expect(result[index], verses[selected],
          reason: 'adjusted index must point to the originally selected verse');
    });

    test('selected verse is at returned index after clamping', () {
      final selected = 8;
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, selected, 4);
      expect(result[index], verses[selected],
          reason: 'adjusted index must point to the originally selected verse');
    });

    test('window of 4 starting in middle contains expected verses', () {
      final (result, _) = HomeFlashcardService.batchWindow(verses, 5, 4);
      expect(result.map((v) => v.id), [5, 6, 7, 8]);
    });

    test('window clamps to list end when index is near end', () {
      final (result, _) = HomeFlashcardService.batchWindow(verses, 8, 4);
      expect(result.map((v) => v.id), [6, 7, 8, 9],
          reason: 'window should slide back to fit within list bounds');
    });

    test('batchSize of 1 extracts single selected verse', () {
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, 7, 1);
      expect(result.length, 1);
      expect(result[index], verses[7]);
    });

    test('clamps out-of-range index to valid bounds', () {
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, 99, 4);
      expect(index, lessThan(result.length),
          reason: 'index must be within result bounds');
      expect(result[index], verses[9],
          reason: 'clamped index should point to last verse');
    });

    test('clamps negative index to zero', () {
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, -5, 4);
      expect(index, 0);
      expect(result[index], verses[0]);
    });

    test('returns empty list unchanged', () {
      final (result, index) =
          HomeFlashcardService.batchWindow([], 0, 4);
      expect(result, isEmpty);
      expect(index, 0);
    });
  });

  group('resolveVersesAndIndex', () {
    late List<Verse> verses;

    setUp(() {
      verses = List.generate(10, (i) => _verse(i));
    });

    test('no selection returns batched window from start', () {
      final (result, index) =
          HomeFlashcardService.resolveVersesAndIndex(verses, {}, 4);
      expect(result.length, 4);
      expect(index, 0);
    });

    test('single selection starts batch at selected verse', () {
      final selected = verses[5];
      final (result, index) = HomeFlashcardService.resolveVersesAndIndex(
          verses, {selected.id: selected}, 4);
      expect(result[index].id, selected.id,
          reason: 'returned index must point to the selected verse');
      expect(result.length, 4);
    });

    test('multi selection returns only selected verses without batching', () {
      final sel = {verses[2].id: verses[2], verses[7].id: verses[7]};
      final (result, index) =
          HomeFlashcardService.resolveVersesAndIndex(verses, sel, 4);
      expect(result.length, 2);
      expect(index, 0);
      expect(result.map((v) => v.id), containsAll([2, 7]));
    });

    test('multi selection preserves display order not tap order', () {
      // Select verse 7 first, then verse 2 (reverse of display order)
      final sel = {verses[7].id: verses[7], verses[2].id: verses[2]};
      final (result, index) =
          HomeFlashcardService.resolveVersesAndIndex(verses, sel, 4);
      expect(result.map((v) => v.id).toList(), [2, 7],
          reason: 'should follow display order, not selection/tap order');
    });

    test('single selection with missing id falls back to index 0', () {
      final missing = _verse(99);
      final (result, index) = HomeFlashcardService.resolveVersesAndIndex(
          verses, {missing.id: missing}, 4);
      expect(index, 0);
      expect(result.length, 4);
    });

    test('single selection near end clamps batch window correctly', () {
      final selected = verses[9]; // last verse
      final (result, index) = HomeFlashcardService.resolveVersesAndIndex(
          verses, {selected.id: selected}, 4);
      expect(result[index].id, selected.id,
          reason: 'selected verse must be reachable at returned index');
      expect(result.length, 4);
      expect(result.map((v) => v.id), [6, 7, 8, 9],
          reason: 'window should slide back to include selected verse');
    });
  });
}
