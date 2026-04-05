import 'dart:ui';

import 'package:app_core/app_core.dart';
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

    test('Hebrews reference should have correct rank', () async {
      const reference = "Hebrews 4:12-13";
      
      // Test book lookup
      final book = VerseUtil.book(reference, books);
      final rank = VerseUtil.rank(reference, books);
      
      // Should return the correct book
      expect(book.key, 'HEB');
      expect(book.index, 73);
      
      // Should return the correct rank (73 * 1000000 + 4 * 1000 + 12 = 73004012)
      expect(rank, 73004012);
    });

    test('Other English books should also have consistent ranking', () async {
      // Test a few other books to ensure the issue isn't widespread
      final testCases = [
        {'ref': 'Genesis 1:1', 'rank': 1001001},
        {'ref': 'James 1:1', 'rank': 74001001},
        {'ref': 'Revelation 22:21', 'rank': 81022021},
        {'ref': 'Jude 24', 'rank': 80001024},  // Single chapter book: ch 1, v 24
        {'ref': 'Jude 24-25', 'rank': 80001024},  // Range should not affect rank
      ];
      
      for (final testCase in testCases) {
        final ref = testCase['ref'] as String;
        final expectedRank = testCase['rank'] as int;
        
        final rank = VerseUtil.rank(ref, books);
        
        expect(rank, expectedRank, reason: 'Failed for $ref');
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

    test('Korean 1 John with space should be recognized', () async {
      // Test the exact format used in the app: "요한1서 1:5-10"
      expect(VerseUtil.book("요한1서 1:5-10", books).key, '1JN');
      expect(VerseUtil.book("요한1서 1:5-10", books).index, 77);
      expect(VerseUtil.rank("요한1서 1:5-10", books), 77001005);

      // Test sorting order - these should be in canonical order
      final refs = [
        '요한1서 1:5-10',   // chapter 1
        '요한1서 2:15-17',  // chapter 2
        '요한1서 4:15',     // chapter 4
        '요한1서 5:14-15',  // chapter 5
      ];

      final ranks = refs.map((r) => VerseUtil.rank(r, books)).toList();

      // Verify ranks are in ascending order (canonical)
      for (int i = 0; i < ranks.length - 1; i++) {
        expect(ranks[i] < ranks[i + 1], isTrue,
          reason: '${refs[i]} (${ranks[i]}) should be before ${refs[i + 1]} (${ranks[i + 1]})');
      }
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

    test('parses Japanese reference with middle dot delimiter', () {
      expect(VerseUtil.rank("マタイによる福音書28・1～10", books), 55028001);
    });

    test('parses Japanese reference with chapter word delimiter', () {
      expect(VerseUtil.rank("マタイによる福音書28章16～20節", books), 55028016);
    });

    test('recognizes fullwidth tilde as range delimiter', () {
      // ～ (U+FF5E fullwidth tilde) is commonly used in Japanese
      expect(VerseUtil.hasRange("一ヨハ3・16～18", books), isTrue);
      expect(VerseUtil.last("一ヨハ3・16～18", books), 18);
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
      expect(VerseUtil.rank("哥林多前书 11:23下—26上", books), 61011023);
      expect(VerseUtil.rank("哥林多前书 11 : 23 ～ 26", books), 61011023);
      expect(VerseUtil.rank("犹大书 24至25", books), 80001024);
      expect(VerseUtil.rank("犹大书 24 - 25", books), 80001024);
      expect(VerseUtil.rank("约翰一书 1:1", books), 77001001);
    });
  });

  group('VerseUtil Dutch books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('nl'), Canon.protestant);
    });

    test('Dutch NBG51 abbreviations with chapter should be ranked', () async {
      expect(VerseUtil.rank("1 Kor. 10", books), 61010000);
      expect(VerseUtil.rank("2 Kor. 5", books), 62005000);
      expect(VerseUtil.rank("Recht. 5", books), 7005000);
      expect(VerseUtil.rank("Marc. 1", books), 56001000);
      expect(VerseUtil.rank("Luc. 2", books), 57002000);
      expect(VerseUtil.rank("Ezech. 37", books), 26037000);
      expect(VerseUtil.rank("Klaagl. 3", books), 25003000);
      expect(VerseUtil.rank("Hebr. 11", books), 73011000);
      expect(VerseUtil.rank("1 Tes. 5", books), 67005000);
      expect(VerseUtil.rank("Filip. 4", books), 65004000);
      expect(VerseUtil.rank("Hoogl. 2", books), 22002000);
    });

    test('Dutch NBG51 abbreviations with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("1 Kor. 10:10", books), 61010010);
      expect(VerseUtil.rank("2 Kor. 5:17", books), 62005017);
      expect(VerseUtil.rank("Recht. 5:3", books), 7005003);
      expect(VerseUtil.rank("Marc. 1:1", books), 56001001);
      expect(VerseUtil.rank("Luc. 2:10", books), 57002010);
      expect(VerseUtil.rank("Ezech. 37:1", books), 26037001);
      expect(VerseUtil.rank("Klaagl. 3:22", books), 25003022);
      expect(VerseUtil.rank("Hebr. 11:1", books), 73011001);
      expect(VerseUtil.rank("1 Tes. 5:16", books), 67005016);
      expect(VerseUtil.rank("Filip. 4:13", books), 65004013);
      expect(VerseUtil.rank("Filem. 1:1", books), 72001001);
    });

    test('Dutch short forms should be ranked', () async {
      expect(VerseUtil.rank("Gn 1:1", books), 1001001);
      expect(VerseUtil.rank("Mk 1:1", books), 56001001);
      expect(VerseUtil.rank("Lk 1:1", books), 57001001);
    });

    test('Dutch period format for numbered books should be ranked', () async {
      expect(VerseUtil.rank("1. Kor 1:1", books), 61001001);
      expect(VerseUtil.rank("2. Sam 1:1", books), 10001001);
      expect(VerseUtil.rank("1. Joh 1:1", books), 77001001);
    });

    test('Dutch full book names should be ranked', () async {
      expect(VerseUtil.rank("Genesis 1:1", books), 1001001);
      expect(VerseUtil.rank("Openbaring 21:1", books), 81021001);
      expect(VerseUtil.rank("Handelingen 2:38", books), 59002038);
      expect(VerseUtil.rank("1 Korinthiërs 13:4", books), 61013004);
    });
  });

  group('VerseUtil Hebrew books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('he'), Canon.protestant);
    });

    test('Hebrew abbreviations with chapter should be ranked', () async {
      expect(VerseUtil.rank("בר 1", books), 1001000);    // Genesis
      expect(VerseUtil.rank("שמ 20", books), 2020000);    // Exodus
      expect(VerseUtil.rank("תה 23", books), 19023000);   // Psalms
      expect(VerseUtil.rank("יש 53", books), 23053000);   // Isaiah
      expect(VerseUtil.rank("מת 5", books), 55005000);    // Matthew
      expect(VerseUtil.rank("יוח 3", books), 58003000);   // John
    });

    test('Hebrew partial abbreviations should be ranked', () async {
      expect(VerseUtil.rank("בראשית 1:1", books), 1001001);   // Full name
      expect(VerseUtil.rank("בראש 1:1", books), 1001001);     // Partial
      expect(VerseUtil.rank("ברא 1:1", books), 1001001);      // Shorter partial
      expect(VerseUtil.rank("בר 1:1", books), 1001001);       // Shortest abbreviation
    });

    test('Hebrew numbered books with Hebrew letters should be ranked', () async {
      expect(VerseUtil.rank("א שמ 1:1", books), 9001001);    // 1 Samuel
      expect(VerseUtil.rank("ב שמ 1:1", books), 10001001);   // 2 Samuel
      expect(VerseUtil.rank("א מל 1:1", books), 11001001);   // 1 Kings
      expect(VerseUtil.rank("ב מל 1:1", books), 12001001);   // 2 Kings
      expect(VerseUtil.rank("א יוח 1:1", books), 77001001);  // 1 John
      expect(VerseUtil.rank("ב יוח 1:1", books), 78001001);  // 2 John
      expect(VerseUtil.rank("ג יוח 1:1", books), 79001001);  // 3 John
    });

    test('Hebrew numbered books with Arabic numerals should be ranked', () async {
      expect(VerseUtil.rank("1 שמ 1:1", books), 9001001);    // 1 Samuel
      expect(VerseUtil.rank("2 שמ 1:1", books), 10001001);   // 2 Samuel
      expect(VerseUtil.rank("1 קו 13:4", books), 61013004);  // 1 Corinthians
      expect(VerseUtil.rank("2 קו 5:17", books), 62005017);  // 2 Corinthians
    });

    test('Hebrew book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("בר 1:1", books), 1001001);
      expect(VerseUtil.rank("תהילים 119:11", books), 19119011);
      expect(VerseUtil.rank("ישעיה 53:5", books), 23053005);
      expect(VerseUtil.rank("יוחנן 3:16", books), 58003016);
      expect(VerseUtil.rank("רומיים 8:28", books), 60008028);
    });

    test('Hebrew disambiguation: JOS vs JUD (יהו prefix)', () async {
      expect(VerseUtil.book("יהוש 1:1", books).key, 'JOS');     // Joshua abbreviation
      expect(VerseUtil.book("יהושע 1:1", books).key, 'JOS');    // Joshua full
      expect(VerseUtil.book("יהוד 1:1", books).key, 'JUD');     // Jude abbreviation
      expect(VerseUtil.book("יהודה 1:1", books).key, 'JUD');    // Jude full
    });

    test('Hebrew disambiguation: NEH vs NAM (נח prefix)', () async {
      expect(VerseUtil.book("נחמ 1:1", books).key, 'NEH');      // Nehemiah abbreviation
      expect(VerseUtil.book("נחמיה 1:1", books).key, 'NEH');    // Nehemiah full
      expect(VerseUtil.book("נח 1:1", books).key, 'NAM');       // Nahum abbreviation
      expect(VerseUtil.book("נחום 1:1", books).key, 'NAM');     // Nahum full
    });

    test('Hebrew disambiguation: OBA vs HEB (עב/עו prefix)', () async {
      expect(VerseUtil.book("עו 1:1", books).key, 'OBA');       // Obadiah official abbreviation
      expect(VerseUtil.book("עובדיה 1:1", books).key, 'OBA');   // Obadiah full
      expect(VerseUtil.book("עבר 1:1", books).key, 'HEB');      // Hebrews abbreviation
      expect(VerseUtil.book("עברים 1:1", books).key, 'HEB');    // Hebrews full
    });

    test('Hebrew disambiguation: PHP vs PHM (פיל prefix)', () async {
      expect(VerseUtil.book("פיליפ 1:1", books).key, 'PHP');    // Philippians abbreviation
      expect(VerseUtil.book("פיליפי 4:13", books).key, 'PHP');  // Philippians full
      expect(VerseUtil.book("פילימ 1:1", books).key, 'PHM');    // Philemon abbreviation
      expect(VerseUtil.book("פילימון 1:1", books).key, 'PHM');  // Philemon full
    });

    test('Hebrew gematria chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("בראשית א׳,ג׳", books), 1001003);
      expect(VerseUtil.rank("תהילים קי״ט,י״א", books), 19119011);
      expect(VerseUtil.rank("ישעיה נ״ג,ה׳", books), 23053005);
      expect(VerseUtil.rank("יוחנן ג׳,ט״ז", books), 58003016);
    });

    test('Hebrew gematria chapter extraction', () async {
      expect(VerseUtil.chapter("בראשית כ״ג,ד׳", books), 23);
      expect(VerseUtil.chapter("תהילים קי״ט,א׳", books), 119);
      expect(VerseUtil.chapter("בראשית א׳,ג׳", books), 1);
    });

    test('Hebrew gematria verse extraction', () async {
      expect(VerseUtil.first("בראשית כ״ג,ד׳", books), 4);
      expect(VerseUtil.first("תהילים קי״ט,י״א", books), 11);
      expect(VerseUtil.first("בראשית א׳,ג׳", books), 3);
    });

    test('Hebrew gematria range detection', () async {
      expect(VerseUtil.hasRange("תהילים קי״ט,א׳-ח׳", books), isTrue);
      expect(VerseUtil.last("תהילים קי״ט,א׳-ח׳", books), 8);
    });

    test('Hebrew gematria with Western digit fallback', () async {
      // Legacy references with Western digits should still work
      expect(VerseUtil.rank("בראשית 1:3", books), 1001003);
      expect(VerseUtil.chapter("בראשית 23:4", books), 23);
      expect(VerseUtil.first("בראשית 23:4", books), 4);
    });

    test('Hebrew gematria numbered books should be ranked', () async {
      expect(VerseUtil.rank("א שמ א׳,א׳", books), 9001001);   // 1 Samuel
      expect(VerseUtil.rank("ב שמ א׳,א׳", books), 10001001);  // 2 Samuel
    });
  });

  group('VerseUtil Arabic books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('ar'), Canon.protestant);
    });

    test('Arabic abbreviations with chapter should be ranked', () async {
      expect(VerseUtil.rank("تك 1", books), 1001000);    // Genesis
      expect(VerseUtil.rank("خر 20", books), 2020000);    // Exodus
      expect(VerseUtil.rank("مز 23", books), 19023000);   // Psalms
      expect(VerseUtil.rank("اش 53", books), 23053000);   // Isaiah
      expect(VerseUtil.rank("مت 5", books), 55005000);    // Matthew
      expect(VerseUtil.rank("يو 3", books), 58003000);    // John
    });

    test('Arabic partial abbreviations should be ranked', () async {
      expect(VerseUtil.rank("تكوين 1:1", books), 1001001);   // Full name
      expect(VerseUtil.rank("تكو 1:1", books), 1001001);     // Partial
      expect(VerseUtil.rank("تك 1:1", books), 1001001);      // Shortest
    });

    test('Arabic previously swapped entries should work correctly', () async {
      // These were previously swapped (key=full name, value=abbreviation)
      final jobBook = VerseUtil.book("أيوب 1:1", books);
      expect(jobBook.key, 'JOB');
      expect(jobBook.name, 'أيوب');

      final psaBook = VerseUtil.book("مزامير 23:1", books);
      expect(psaBook.key, 'PSA');
      expect(psaBook.name, 'مزامير');

      // Abbreviations should also work
      expect(VerseUtil.book("أي 1:1", books).key, 'JOB');
      expect(VerseUtil.book("مز 23:1", books).key, 'PSA');
    });

    test('Arabic numbered books with Arabic numerals should be ranked', () async {
      expect(VerseUtil.rank("1 صم 1:1", books), 9001001);    // 1 Samuel
      expect(VerseUtil.rank("2 صم 1:1", books), 10001001);   // 2 Samuel
      expect(VerseUtil.rank("1 كو 13:4", books), 61013004);  // 1 Corinthians
      expect(VerseUtil.rank("2 كو 5:17", books), 62005017);  // 2 Corinthians
      expect(VerseUtil.rank("1 يو 1:1", books), 77001001);   // 1 John
      expect(VerseUtil.rank("2 يو 1:1", books), 78001001);   // 2 John
      expect(VerseUtil.rank("3 يو 1:1", books), 79001001);   // 3 John
    });

    test('Arabic numbered books with Arabic-Indic numerals should be ranked', () async {
      expect(VerseUtil.rank("١ صم 1:1", books), 9001001);    // 1 Samuel
      expect(VerseUtil.rank("٢ صم 1:1", books), 10001001);   // 2 Samuel
      expect(VerseUtil.rank("١ كو 13:4", books), 61013004);  // 1 Corinthians
      expect(VerseUtil.rank("٢ كو 5:17", books), 62005017);  // 2 Corinthians
    });

    test('Arabic book with chapter and verse should be ranked', () async {
      expect(VerseUtil.rank("تك 1:1", books), 1001001);
      expect(VerseUtil.rank("مزامير 119:11", books), 19119011);
      expect(VerseUtil.rank("متى 5:3", books), 55005003);
      expect(VerseUtil.rank("يوحنا 3:16", books), 58003016);
      expect(VerseUtil.rank("رومية 8:28", books), 60008028);
    });

    test('Arabic-Indic chapter and verse should be parsed', () async {
      expect(VerseUtil.chapter("متى ١١:٢", books), 11);
      expect(VerseUtil.first("متى ١١:٢", books), 2);
      expect(VerseUtil.rank("متى ١١:٢", books), 55011002);
    });

    test('Arabic-Indic range detection', () async {
      expect(VerseUtil.hasRange("متى ٥:٣-٤", books), isTrue);
      expect(VerseUtil.last("متى ٥:٣-٤", books), 4);
    });

    test('Arabic Colossians vs Corinthians disambiguation', () async {
      // كو alone should match Colossians
      expect(VerseUtil.book("كو 3:23", books).key, 'COL');
      // 1 كو should match 1 Corinthians
      expect(VerseUtil.book("1 كو 13:4", books).key, '1CO');
      // كور should match 1 Corinthians pattern (not Colossians)
      expect(VerseUtil.book("1 كور 13:4", books).key, '1CO');
    });
  });

  group('VerseUtil Urdu books', () {
    late Map<String, Book> books;

    setUpAll(() async {
      books = await BookService().loadBooks(const Locale('ur'), Canon.protestant);
    });

    test('Urdu full book names should be ranked', () async {
      expect(VerseUtil.rank("پیدائش 1:1", books), 1001001);    // Genesis
      expect(VerseUtil.rank("زبور 23:1", books), 19023001);     // Psalms
      expect(VerseUtil.rank("یسعیاہ 53:5", books), 23053005);   // Isaiah
      expect(VerseUtil.rank("متی 5:3", books), 55005003);       // Matthew (no diacritics)
      expect(VerseUtil.rank("یوحنا 3:16", books), 58003016);    // John
      expect(VerseUtil.rank("رومیوں 8:28", books), 60008028);   // Romans
    });

    test('Urdu abbreviations should be ranked', () async {
      expect(VerseUtil.rank("پید 1:1", books), 1001001);       // Genesis short
      expect(VerseUtil.rank("خر 20:1", books), 2020001);        // Exodus short
      expect(VerseUtil.rank("زب 23:1", books), 19023001);       // Psalms short
      expect(VerseUtil.rank("یرم 1:1", books), 24001001);       // Jeremiah short
      expect(VerseUtil.rank("مت 5:3", books), 55005003);        // Matthew short
      expect(VerseUtil.rank("مرق 1:1", books), 56001001);       // Mark short
      expect(VerseUtil.rank("لوق 2:10", books), 57002010);      // Luke short
      expect(VerseUtil.rank("یوح 3:16", books), 58003016);      // John short
    });

    test('Urdu numbered books should be ranked', () async {
      expect(VerseUtil.rank("اول سم 1:1", books), 9001001);     // 1 Samuel
      expect(VerseUtil.rank("دوم سم 1:1", books), 10001001);    // 2 Samuel
      expect(VerseUtil.rank("1 کرن 13:4", books), 61013004);    // 1 Corinthians
      expect(VerseUtil.rank("2 کرن 5:17", books), 62005017);    // 2 Corinthians
      expect(VerseUtil.rank("۱ یوح 1:1", books), 77001001);     // 1 John (Urdu numeral)
      expect(VerseUtil.rank("۲ یوح 1:1", books), 78001001);     // 2 John (Urdu numeral)
      expect(VerseUtil.rank("۳ یوح 1:1", books), 79001001);     // 3 John (Urdu numeral)
    });

    test('Urdu fixed names without spaces should be ranked', () async {
      // These had incorrect spaces in the original file
      expect(VerseUtil.book("عزرا 7:10", books).key, 'EZR');
      expect(VerseUtil.book("حزقیایل 37:1", books).key, 'EZK');
      expect(VerseUtil.book("ناحوم 1:7", books).key, 'NAM');
    });
  });

  group('VerseUtil due date scheduling', () {
    final today = LocalDate(2026, 1, 1);

    test('dueOffset caps at MAX_REVIEW_LIMIT for high levels', () {
      // 2^9 = 512, still below cap
      expect(VerseUtil.dueOffset(10, reviewFrequency: 2.0), 512);
      // 2^10 = 1024, exceeds MAX_REVIEW_LIMIT (999) → capped
      expect(VerseUtil.dueOffset(11, reviewFrequency: 2.0), MAX_REVIEW_LIMIT);
      // Much higher level still capped at the same limit
      expect(VerseUtil.dueOffset(50, reviewFrequency: 2.0), MAX_REVIEW_LIMIT);
    });

    test('due() uses dueOffset when reviewLimit is unlimited (0)', () {
      // reviewLimit=0 means unlimited, so due date = review + dueOffset
      final due = VerseUtil.due(
        review: today, level: 3, reviewLimit: 0, reviewFrequency: 2.0,
      );
      // dueOffset(3, 2.0) = 2^2 = 4
      expect(due, today + 4);
    });

    test('due() applies reviewLimit when smaller than dueOffset', () {
      // dueOffset(10, 2.0) = 512, but reviewLimit = 100 is smaller
      final due = VerseUtil.due(
        review: today, level: 10, reviewLimit: 100, reviewFrequency: 2.0,
      );
      expect(due, today + 100);
    });

    test('due() uses dueOffset when reviewLimit is larger', () {
      // dueOffset(3, 2.0) = 4, reviewLimit = 100 is larger → uses offset
      final due = VerseUtil.due(
        review: today, level: 3, reviewLimit: 100, reviewFrequency: 2.0,
      );
      expect(due, today + 4);
    });

    test('due() never exceeds MAX_REVIEW_LIMIT even with unlimited reviewLimit', () {
      // High level with unlimited reviewLimit: capped by dueOffset's MAX_REVIEW_LIMIT
      final due = VerseUtil.due(
        review: today, level: 50, reviewLimit: 0, reviewFrequency: 2.0,
      );
      expect(due, today + MAX_REVIEW_LIMIT);
    });

    test('due() returns commit date for unreviewed verses', () {
      final commitDate = LocalDate(2025, 6, 15);
      final due = VerseUtil.due(
        commit: commitDate, review: null, level: null,
        reviewLimit: 100, reviewFrequency: 2.0,
      );
      expect(due, commitDate);
    });
  });

  group('VerseUtil verse subdivisions', () {
    late Map<String, Book> testBooks;
    late Map<String, Book> chineseBooks;

    setUpAll(() {
      // Create test books directly to ensure Jude is available
      testBooks = {
        'Jude': Book('JUD', 80, 'Jude', 'Jude', 'ju?de?'),
        'Genesis': Book('GEN', 1, 'Genesis', 'Genesis', 'g(n|en?|enesis)'),
      };
      
      // Create Chinese test books
      chineseBooks = {
        '约翰一书': Book('1JN', 77, '约翰一书', '约翰一书', '约翰一书'),
        '約翰一書': Book('1JN', 77, '約翰一書', '約翰一書', '約翰一書'),
      };
    });

    test('should handle valid single-character verse subdivisions', () {
      // First test that basic parsing works without subdivision
      expect(VerseUtil.first("Jude 24", testBooks), 24);
      expect(VerseUtil.book("Jude 24a", testBooks).key, 'JUD');
      
      // Test valid Latin subdivisions (single character) 
      expect(VerseUtil.first("Jude 24a", testBooks), 24);
      expect(VerseUtil.first("Jude 24b", testBooks), 24);
      expect(VerseUtil.rank("Jude 24a", testBooks), 80001024);
      expect(VerseUtil.rank("Jude 24b", testBooks), 80001024);
    });

    test('should handle Chinese subdivision characters', () {
      // Test Chinese position indicators: 上 (above/top), 中 (middle), 下 (below/bottom)
      expect(VerseUtil.book("约翰一书 4:16上", chineseBooks).key, '1JN');
      expect(VerseUtil.first("约翰一书 4:16上", chineseBooks), 16);
      expect(VerseUtil.rank("约翰一书 4:16上", chineseBooks), 77004016);
      
      expect(VerseUtil.book("約翰一書 4:16下", chineseBooks).key, '1JN');
      expect(VerseUtil.first("約翰一書 4:16下", chineseBooks), 16);
      expect(VerseUtil.rank("約翰一書 4:16下", chineseBooks), 77004016);
      
      // Test Chinese heavenly stems: 甲, 乙, 丙, 丁
      expect(VerseUtil.book("约翰一书 4:16甲", chineseBooks).key, '1JN');
      expect(VerseUtil.first("约翰一书 4:16甲", chineseBooks), 16);
      expect(VerseUtil.rank("约翰一书 4:16甲", chineseBooks), 77004016);
    });

    test('should handle mixed Latin and Chinese subdivisions', () {
      // Test that both Latin 'a' and Chinese characters work
      expect(VerseUtil.book("约翰一书 4:16a", chineseBooks).key, '1JN');
      expect(VerseUtil.first("约翰一书 4:16a", chineseBooks), 16);
      expect(VerseUtil.rank("约翰一书 4:16a", chineseBooks), 77004016);
    });

    test('should handle single-character subdivisions in ranges', () {
      // Test subdivisions in ranges
      expect(VerseUtil.hasRange("Jude 24b-25", testBooks), isTrue);
      expect(VerseUtil.last("Jude 24b-25", testBooks), 25);
      expect(VerseUtil.first("Jude 24b-25", testBooks), 24);
      expect(VerseUtil.hasRange("Jude 24-25a", testBooks), isTrue);
      expect(VerseUtil.last("Jude 24-25a", testBooks), 25);
      expect(VerseUtil.first("Jude 24-25a", testBooks), 24);
    });
  });
}
