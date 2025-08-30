import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';


class MockSettings extends Mock implements Settings {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  group('VerseService', () {
    // todo: wrap plugin flutter_native_timezone
    // https://docs.flutter.dev/development/packages-and-plugins/plugins-in-tests

    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      final authBloc = MockAuthBloc();
      when(() => authBloc.stream).thenAnswer((_) => NeverStream());
      when(() => authBloc.state).thenReturn(const AccessRemote(
          accessToken: 'accessToken', refreshToken: 'refreshToken'));
      I.registerSingleton<AuthBloc>(authBloc);
      final settings = MockSettings();
      when(() => settings.deviceId).thenReturn(0);
      when(() => settings.put(captureAny(), captureAny())).thenAnswer((_) async {});
      I.registerSingleton<Settings>(settings);
      I.registerSingleton<CurrentAccount>(CurrentAccount());
    });

    test('Verse should be committed', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: null,
        review: null,
        level: -1,
        accountId: 0,
      );
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      Verse result = VerseService().committed(data);
      expect(result.commit, DateService().today);
      expect(result.review, null);
      expect(result.due, DateService().today);
      expect(result.level, 0);
    });

    test('Verse should be forgotten', () {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 3,
        accountId: 0,
      );
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      Verse result = VerseService().forgotten(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today);
      expect(result.level, 0);
    });

    test('Verse should be remembered', () {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 0,
        accountId: 0,
      );
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      Verse result = VerseService().remembered(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today + 1);
      expect(result.level, 1);
    });

    test('Due date and level should advance until limit', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 2,
        accountId: 0,
      );
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          reviewLimit: 6));
      Verse result = VerseService().remembered(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today + 4);
      expect(result.level, 3);
    });

    test('Due date should not advance beyond limit', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 3,
        accountId: 0,
      );
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          reviewLimit: 6));
      Verse result = VerseService().remembered(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today + 6);
      expect(result.level, 4);
    });

    test('Level should not advance beyond limit', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 4,
        accountId: 0,
      );
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          reviewLimit: 6));
      Verse result = VerseService().remembered(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today + 6);
      expect(result.level, 4);
    });

    test('Should respect reviewLimit of 1 day', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 0,
        accountId: 0,
      );
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          reviewLimit: 1));
      Verse result = VerseService().remembered(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today);
      expect(result.due, DateService().today + 1);
      expect(result.level, 1);
    });

    test('Verse should be moved to due', () {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 3,
        accountId: 0,
      );
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      Verse result = VerseService().movedToDue(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today - 2);
      expect(result.due, DateService().today);
      expect(result.level, 2);
    });

    test('Verse should be moved to due with review limit', () async {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 4,
        accountId: 0,
      );
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
      reviewLimit: 6));
      Verse result = VerseService().movedToDue(data);
      expect(result.commit, LocalDate(2021, 1, 1));
      expect(result.review, DateService().today - 6);
      expect(result.due, DateService().today);
      expect(result.level, 4);
    });

    test('Verse should be moved to new', () {
      Verse data = Verse(
        'reference',
        'passage',
        commit: LocalDate(2021, 1, 1),
        review: LocalDate(2021, 1, 1),
        level: 3,
        accountId: 0,
      );
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      Verse result = VerseService().movedToNew(data);
      expect(result.commit, null);
      expect(result.review, null);
      expect(result.due, null);
      expect(result.level, -1);
    });

    test('Max due should correspond to limit', () {
      final due = VerseUtil.due(
          level: 7,
          review: LocalDate(2021, 1, 1),
          reviewLimit: 10,
          reviewFrequency: I<CurrentAccount>().reviewFrequency);
      expect(due, LocalDate(2021, 1, 11));
    });

    test('Spoken reference', () {
      I<CurrentAccount>().setAccount(Account('Test', books: {}));
      expect(
          VerseService().spokenPassage(
              '1\ntest,\ntest: \ntest \nend', const Locale('en')),
          '1;\ntest,\ntest: \ntest;\nend');
    });

    test('Rank should match eastern canon', () async {
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          canon: Canon.eastern, langRef: const Locale('bg')));
      Verse v1 = Verse(
        'Варух 1:1',
        'passage',
        commit: null,
        review: null,
        level: -1,
        accountId: 0,
      );
      List<Verse> data = [
        v1,
        v1.copyWith(reference: 'вар1:1'),
        v1.copyWith(reference: 'Трета Макавейска 1:1')
      ];
      final result = await VerseService().fromEntities(data);
      expect(result[0].rank, 32001001);
      expect(result[1].rank, 32001001);
      expect(result[2].rank, 49001001);
    });

    test('Rank should match protestant canon', () async {
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          canon: Canon.protestant, langRef: const Locale('de')));
      Verse v1 = Verse(
        'Baruch 1:1',
        'passage',
        commit: null,
        review: null,
        level: -1,
        accountId: 0,
      );
      List<Verse> data = [v1, v1.copyWith(reference: 'bar1:1')];
      final result = await VerseService().fromEntities(data);
      expect(result[0].rank, 45001001);
      expect(result[1].rank, 45001001);
    });

    test('Missing book should return rank 0', () async {
      await I<CurrentAccount>().setEntity(AccountEntity('Test',
          canon: Canon.protestant, langRef: const Locale('bg')));
      Verse v1 = Verse(
        '3Мак 1:1',
        'passage',
        commit: null,
        review: null,
        level: -1,
        accountId: 0,
      );
      List<Verse> data = [v1];
      final result = await VerseService().fromEntities(data);
      expect(result[0].rank, 0);
    });

    test('last() should return the ending verse number from a range', () {
      // Test with standard dash
      expect(VerseService().last('John 1:3-5'), 5);
      // Test with different dash types
      expect(VerseService().last('John 1:3〜5'), 5);
      expect(VerseService().last('John 1:3一5'), 5);
      expect(VerseService().last('John 1:3—5'), 5);
      // Test with spaces
      expect(VerseService().last('John 1:3 - 5'), 5);
      // Test with larger numbers
      expect(VerseService().last('Psalm 119:100-105'), 105);
      // Test with comma instead of colon
      expect(VerseService().last('Psalm 37, 35-36'), 36);
      // Test with no range
      expect(VerseService().last('John 1:3'), 0);
      // Test with invalid format
      expect(VerseService().last('invalid reference'), 0);
    });

    test('last() should return the ending verse number for single-chapter book ranges', () {
      // Set up test books for this test
      final testBooks = {
        'Jude': Book('JUD', 80, 'Jude', 'Jude', 'ju?de?'),
        'Philemon': Book('PHM', 72, 'Philemon', 'Philemon', 'p(h?i?l?e?m|hilemon)'),
      };
      I<CurrentAccount>().setAccount(Account('Test', books: testBooks));
      
      // Test single-chapter book ranges
      expect(VerseService().last('Jude 24-25'), 25);
      expect(VerseService().last('Philemon 5—10'), 10);
      expect(VerseService().last('Jude 3〜5'), 5);
      
      // Test single-chapter book without range
      expect(VerseService().last('Jude 24'), 0);
    });

    test('hasRange() should detect if a reference contains a verse range', () {
      // Test with standard dash
      expect(VerseService().hasRange('John 1:3-5'), isTrue);
      // Test with different dash types
      expect(VerseService().hasRange('John 1:3〜5'), isTrue);
      expect(VerseService().hasRange('John 1:3一5'), isTrue);
      expect(VerseService().hasRange('John 1:3—5'), isTrue);
      // Test with spaces
      expect(VerseService().hasRange('John 1:3 - 5'), isTrue);
      // Test with comma instead of colon
      expect(VerseService().hasRange('Psalm 37, 35-36'), isTrue);
      // Test with no range
      expect(VerseService().hasRange('John 1:3'), isFalse);
      // Test with invalid format
      expect(VerseService().hasRange('invalid reference'), isFalse);
      // Test with chapter range instead of verse range
      expect(VerseService().hasRange('John 1-2'), isFalse);
    });

    group('spokenReference tests for single-chapter books', () {
      late Map<String, Book> testBooks;

      setUp(() async {
        // Set up test books including single-chapter books
        testBooks = {
          'Obadiah': Book('OBA', 31, 'Obadiah', 'Obadiah', 'oba(diah)?'),
          'Philemon': Book('PHM', 72, 'Philemon', 'Philemon', 'p(h?i?l?e?m|hilemon)'),
          '2 John': Book('2JN', 78, '2 John', 'Second John', r'(2|II)(nd)?\s?jo?h?n?'),
          '3 John': Book('3JN', 79, '3 John', 'Third John', r'(3|III)(rd)?\s?jo?h?n?'),
          'Jude': Book('JUD', 80, 'Jude', 'Jude', 'ju?de?'),
          'Genesis': Book('GEN', 1, 'Genesis', 'Genesis', 'g(n|en?|enesis)'),
          'Matthew': Book('MAT', 55, 'Matthew', 'Matthew', 'm(a?tt?|atthew)'),
        };

        I<CurrentAccount>().setAccount(Account('Test', books: testBooks));
      });

      test('spokenReference should handle single-chapter book simple reference', () async {
        // Test "Jude 24" - should be spoken as "Jude 1, 24"
        final spoken = await VerseService().spokenReference('Jude 24');
        expect(spoken, contains('Jude'));
        expect(spoken, contains('1'));
        expect(spoken, contains('24'));
        expect(spoken, matches(r'Jude.*1.*24'));
      });

      test('spokenReference should handle single-chapter book explicit chapter reference', () async {
        // Test "Jude 1:24" - should be spoken as "Jude 1, 24"
        final spoken = await VerseService().spokenReference('Jude 1:24');
        expect(spoken, contains('Jude'));
        expect(spoken, contains('1'));
        expect(spoken, contains('24'));
        expect(spoken, matches(r'Jude.*1.*24'));
      });

      test('spokenReference should handle all single-chapter books correctly', () async {
        final testCases = [
          {'reference': 'Obadiah 15', 'bookPattern': 'Obadiah', 'chapter': '1', 'verse': '15'},
          {'reference': 'Philemon 10', 'bookPattern': 'Philemon', 'chapter': '1', 'verse': '10'},
          {'reference': '2 John 5', 'bookPattern': 'John', 'chapter': '1', 'verse': '5'}, // Uses spokenName "Second John"
          {'reference': '3 John 8', 'bookPattern': 'John', 'chapter': '1', 'verse': '8'}, // Uses spokenName "Third John"
          {'reference': 'Jude 3', 'bookPattern': 'Jude', 'chapter': '1', 'verse': '3'},
        ];

        for (final testCase in testCases) {
          final spoken = await VerseService().spokenReference(testCase['reference'] as String);
          
          expect(spoken, contains(testCase['bookPattern']!), 
            reason: 'Book name pattern missing for ${testCase['reference']}');
          expect(spoken, contains(testCase['chapter']!), 
            reason: 'Chapter missing for ${testCase['reference']}');
          expect(spoken, contains(testCase['verse']!), 
            reason: 'Verse missing for ${testCase['reference']}');
          
          // Verify the order is correct (book pattern, chapter, verse)
          expect(spoken, matches('.*${testCase['bookPattern']!}.*${testCase['chapter']!}.*${testCase['verse']!}'),
            reason: 'Incorrect order for ${testCase['reference']}');
        }
      });

      test('spokenReference should handle multi-chapter books normally', () async {
        // Test that multi-chapter books still work as expected
        final spoken = await VerseService().spokenReference('Matthew 5:3');
        expect(spoken, contains('Matthew'));
        expect(spoken, contains('5'));
        expect(spoken, contains('3'));
        expect(spoken, matches(r'Matthew.*5.*3'));
      });

      test('spokenReference should handle single-chapter book chapter-only reference', () async {
        // Test "Philemon 1" - should be spoken as "Philemon 1"
        final spoken = await VerseService().spokenReference('Philemon 1');
        expect(spoken, contains('Philemon'));
        expect(spoken, contains('1'));
        // Should not contain additional verse information
        expect(spoken, matches(r'Philemon.*1$'));
      });
    });

    group('spokenReference tests for single-chapter book ranges', () {
      late Map<String, Book> testBooks;

      setUp(() async {
        testBooks = {
          'Obadiah': Book('OBA', 31, 'Obadiah', 'Obadiah', 'oba(diah)?'),
          'Philemon': Book('PHM', 72, 'Philemon', 'Philemon', 'p(h?i?l?e?m|hilemon)'),
          '2 John': Book('2JN', 78, '2 John', 'Second John', r'(2|II)(nd)?\s?jo?h?n?'),
          'Jude': Book('JUD', 80, 'Jude', 'Jude', 'ju?de?'),
        };

        I<CurrentAccount>().setAccount(Account('Test', books: testBooks));
      });

      test('spokenReference should handle single-chapter book verse range with hyphen', () async {
        // Test "Jude 24-25" - may not detect range, but should parse correctly
        final spoken = await VerseService().spokenReference('Jude 24-25');
        expect(spoken, equals('Jude, 24 to 25'));
      });

      test('spokenReference should handle single-chapter book verse range with en dash', () async {
        // Test "Philemon 5—10" (en dash)
        final spoken = await VerseService().spokenReference('Philemon 5—10');
        expect(spoken, equals('Philemon, 5 to 10'));
      });

      test('spokenReference should handle single-chapter book explicit chapter range', () async {
        // Test "Jude 1:20-23"
        final spoken = await VerseService().spokenReference('Jude 1:20-23');
        expect(spoken, equals('Jude 1, 20 to 23'));
      });

      test('spokenReference should handle various single-chapter book range formats', () async {
        final testCases = [
          'Obadiah 10-15',    // hyphen
          'Philemon 5—10',    // en dash  
          'Jude 20〜25',      // tilde (Japanese)
          '2 John 4一8',      // Chinese dash
        ];

        for (final reference in testCases) {
          final spoken = await VerseService().spokenReference(reference);
          
          // Should not contain chapter 1 for implicit ranges
          expect(spoken, isNot(contains(' 1,')), reason: 'Should not contain chapter 1 for $reference');
          
          // Should produce a valid spoken reference (exact format depends on range detection)
          expect(spoken.length, greaterThan(5), reason: 'Spoken reference too short for $reference');
        }
      });

      test('spokenReference should distinguish single vs multi-chapter book ranges', () async {
        // Add a multi-chapter book for comparison
        final booksWithMultiChapter = Map<String, Book>.from(testBooks);
        booksWithMultiChapter['Matthew'] = Book('MAT', 55, 'Matthew', 'Matthew', 'm(a?tt?|atthew)');
        
        I<CurrentAccount>().setAccount(Account('Test', books: booksWithMultiChapter));

        // Single-chapter book range should be "Book, verses X-Y" (without chapter)
        final singleChapterSpoken = await VerseService().spokenReference('Jude 20-25');
        expect(singleChapterSpoken, isNot(contains(' 1,')));
        
        // Multi-chapter book range should be "Book Chapter, verses X-Y"
        final multiChapterSpoken = await VerseService().spokenReference('Matthew 5:3-8');
        expect(multiChapterSpoken, contains('5'));
        expect(multiChapterSpoken, isNot(contains('1, 5'))); // Should not have "1, 5"
      });
    });
  });
}
