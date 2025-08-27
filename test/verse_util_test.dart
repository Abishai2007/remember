import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/book_service.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:repository/repository.dart';

final I = GetIt.instance;

class MockSettings extends Mock implements Settings {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VerseUtil English Protestant books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      // Mock Settings for BookService
      final mockSettings = MockSettings();
      when(() => mockSettings.deviceId).thenReturn(123); // deviceId is int
      I.registerSingleton<Settings>(mockSettings);
      
      books = await BookService().loadBooks(const Locale('en'), Canon.protestant);
    });

    tearDownAll(() {
      I.unregister<Settings>();
    });

    test('Hebrews reference should have correct rank with and without precompiled patterns', () async {
      const reference = "Hebrews 4:12-13";
      
      // Test with precompiled patterns
      final precompiledPatterns = VerseUtil.getPrecompiledPatterns('en', books);
      final bookWithPatterns = VerseUtil.book(reference, books, precompiledPatterns: precompiledPatterns);
      final rankWithPatterns = VerseUtil.rank(reference, books, precompiledPatterns: precompiledPatterns);
      
      // Test without precompiled patterns (original implementation)
      final bookWithoutPatterns = VerseUtil.book(reference, books);
      final rankWithoutPatterns = VerseUtil.rank(reference, books);
      
      // Both should return the same book
      expect(bookWithPatterns.key, 'HEB');
      expect(bookWithPatterns.index, 73);
      expect(bookWithoutPatterns.key, 'HEB');
      expect(bookWithoutPatterns.index, 73);
      
      // Both should return the same rank (73 * 1000000 + 4 * 1000 + 12 = 73004012)
      expect(rankWithPatterns, 73004012);
      expect(rankWithoutPatterns, 73004012);
    });

    test('Other English books should also have consistent ranking', () async {
      // Test a few other books to ensure the issue isn't widespread
      final testCases = [
        {'ref': 'Genesis 1:1', 'rank': 1001001},
        {'ref': 'James 1:1', 'rank': 74001001},
        {'ref': 'Revelation 22:21', 'rank': 81022021},
      ];
      
      for (final testCase in testCases) {
        final ref = testCase['ref'] as String;
        final expectedRank = testCase['rank'] as int;
        
        final precompiledPatterns = VerseUtil.getPrecompiledPatterns('en', books);
        final rankWithPatterns = VerseUtil.rank(ref, books, precompiledPatterns: precompiledPatterns);
        final rankWithoutPatterns = VerseUtil.rank(ref, books);
        
        expect(rankWithPatterns, expectedRank, reason: 'Failed for $ref with precompiled patterns');
        expect(rankWithoutPatterns, expectedRank, reason: 'Failed for $ref without precompiled patterns');
      }
    });
  });

  group('VerseUtil Korean books', ()  {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('ko'), Canon.protestant);
    });

    test('Korean book with chapter should be ranked', () async {
      expect(VerseUtil.rank("루가1", books), 57001000);
      expect(VerseUtil.rank("요한1", books), 58001000);
      expect(VerseUtil.rank("요한복음1", books), 58001000);
      expect(VerseUtil.rank("1요한1", books), 77001000);
      expect(VerseUtil.rank("요한1서1", books), 77001000);
    });

    test('Korean book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("루가1:1", books), 57001001);
      expect(VerseUtil.rank("요한1:1", books), 58001001);
      expect(VerseUtil.rank("요한복음1:1", books), 58001001);
      expect(VerseUtil.rank("1요한1:1", books), 77001001);
      expect(VerseUtil.rank("요한1서1:1", books), 77001001);
    });
  });

  group('VerseUtil German books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('de'), Canon.protestant);
    });

    test('German book with chapter should be ranked', () async {
      expect(VerseUtil.rank("Luk. 1", books), 57001000);
      expect(VerseUtil.rank("Joh 1", books), 58001000);
      expect(VerseUtil.rank("Johannes 1", books), 58001000);
      expect(VerseUtil.rank("1.Korinther 11", books), 61011000);
      expect(VerseUtil.rank("1.Joh 1", books), 77001000);
      expect(VerseUtil.rank("1Johannes 1", books), 77001000);
    });

    test('German book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("Luk. 1, 1", books), 57001001);
      expect(VerseUtil.rank("Joh 1,1", books), 58001001);
      expect(VerseUtil.rank("Johannes 1,1", books), 58001001);
      expect(VerseUtil.rank("1.Korinther 11,23-26", books), 61011023);
      expect(VerseUtil.rank("1.Joh 1,1", books), 77001001);
      expect(VerseUtil.rank("1Johannes 1,1", books), 77001001);
    });
  });

  group('VerseUtil Japanese books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('ja'), Canon.protestant);
    });

    test('Japanese book with chapter should be ranked', () async {
      expect(VerseUtil.rank("ルカ1", books), 57001000);
      expect(VerseUtil.rank("ヨハ11", books), 58011000);
      expect(VerseUtil.rank("ヨハネによる福音書1", books), 58001000);
      expect(VerseUtil.rank("ヨハ1 1", books), 77001000);
      expect(VerseUtil.rank("一ヨハ1", books), 77001000);
    });

    test('Japanese book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("ルカによる福1:1", books), 57001001);
      expect(VerseUtil.rank("ヨハネ11:1", books), 58011001);
      expect(VerseUtil.rank("ヨハネによる福音1:1", books), 58001001);
      expect(VerseUtil.rank("ヨハ1 1:1", books), 77001001);
      expect(VerseUtil.rank("ヨハネの手紙一1:1", books), 77001001);
    });
  });

  group('VerseUtil Chinese books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'), Canon.protestant);
    });

    test('Chinese book with chapter should be ranked', () async {
      expect(VerseUtil.rank("路 1", books), 57001000);
      expect(VerseUtil.rank("约翰 1", books), 58001000);
      expect(VerseUtil.rank("林前 11", books), 61011000);
      expect(VerseUtil.rank("约一 1", books), 77001000);
    });

    test('Chinese book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("路加福音 1:1", books), 57001001);
      expect(VerseUtil.rank("约翰福音 1:1", books), 58001001);
      expect(VerseUtil.rank("哥林多前书 11:23-26", books), 61011023);
      expect(VerseUtil.rank("约翰一书 1:1", books), 77001001);
    });
  });
}
