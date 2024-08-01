import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:mocktail/mocktail.dart';

class MockCurrentAccount extends Mock implements CurrentAccount {}

void main() {
  late TextService textService;
  late MockCurrentAccount currentAccount;

  setUp(() {
    if(di.isRegistered<CurrentAccount>()) di.unregister<CurrentAccount>();
    textService = TextService();
    currentAccount = MockCurrentAccount();
    when(() => currentAccount.language).thenReturn(Locale('en'));
    di.registerSingleton<CurrentAccount>(currentAccount);
  });

  group('TextService', () {
    group('lines', () {
      test('should split text into lines', () {
        final text = 'Line 1\nLine 2\nLine 3';
        final lines = textService.lines(text);
        expect(lines, ['Line 1', 'Line 2', 'Line 3']);
      });

      test('should trim whitespace from lines', () {
        final text = '  Line 1\nLine 2  \n  Line 3  ';
        final lines = textService.lines(text);
        expect(lines, ['Line 1', 'Line 2', 'Line 3']);
      });
    });

    group('words', () {
      test('should split text into words', () {
        final text = 'Line 1\nLine 2\nLine 3';
        final words = textService.words(text);
        expect(words, [
          ['Line', '1'],
          ['Line', '2'],
          ['Line', '3']
        ]);
      });

      test('should handle punctuation correctly', () {
        final text = 'Line 1, Line 2. Line 3!';
        final words = textService.words(text);
        expect(words, [
          ['Line', '1', ','],
          ['Line', '2', '.'],
          ['Line', '3', '!']
        ]);
      });

      test('should handle multiple spaces correctly', () {
        final text = 'Line 1  Line 2   Line 3';
        final words = textService.words(text);
        expect(words, [
          ['Line', '1'],
          ['Line', '2'],
          ['Line', '3']
        ]);
      });
    });

    group('splitText', () {
      test('should split text into words for English', () {
        final text = 'This is a test.';
        final words = textService.splitText(text);
        expect(words, ['This', 'is', 'a', 'test', '.']);
      });

      test('should split text into words for Japanese', () {
        when(() => currentAccount.language).thenReturn(Locale('ja'));
        final text = 'これはテストです。';
        final words = textService.splitText(text);
        expect(words, ['これ', 'は', 'テスト', 'です', '。']);
      });
    });

    group('splitReference', () {
      test('should split reference into parts for English', () {
        final reference = 'John 3:16';
        final parts = textService.splitReference(reference);
        expect(parts, ['John', '3', '16']);
      });

      test('should split reference into parts for Japanese', () {
        when(() => currentAccount.language).thenReturn(Locale('ja'));
        final reference = 'ヨハネ 3:16';
        final parts = textService.splitReference(reference);
        expect(parts, ['ヨハネ', '3', '16']);
      });
    });

    group('wordsToText', () {
      test('should return text from words for a single word', () {
        final lines = [['This', 'is', 'a', 'test']];
        final start = Pos(0, 2);
        final text = textService.wordsToText(lines, start, false);
        expect(text, 'a');
      });

      test('should return text from words for multiple words', () {
        final lines = [['This', 'is', 'a', 'test']];
        final start = Pos(0, 1);
        final text = textService.wordsToText(lines, start, true);
        expect(text, 'is a test');
      });
    });

    group('stripPunctuation', () {
      test('should remove punctuation from a word', () {
        final word = 'This, is a test.';
        final strippedWord = textService.stripPunctuation(word);
        expect(strippedWord, 'This is a test');
      });

      test('should handle multiple punctuation marks', () {
        final word = 'This... is a test!';
        final strippedWord = textService.stripPunctuation(word);
        expect(strippedWord, 'This is a test');
      });

      test('should handle leading and trailing punctuation', () {
        final word = ',This is a test.';
        final strippedWord = textService.stripPunctuation(word);
        expect(strippedWord, 'This is a test');
      });

      test('should handle empty word', () {
        final word = '';
        final strippedWord = textService.stripPunctuation(word);
        expect(strippedWord, ' --- ');
      });
    });

    group('stripLinebreaks', () {
      test('should remove line breaks from a word', () {
        final word = 'This\nis a test.';
        final strippedWord = textService.stripLinebreaks(word);
        expect(strippedWord, 'This is a test.');
      });

      test('should handle multiple line breaks', () {
        final word = 'This\n\nis a test.\n';
        final strippedWord = textService.stripLinebreaks(word);
        expect(strippedWord, 'This is a test.');
      });
    });

    group('punctuationBefore', () {
      test('should return the number of punctuation marks before a word', () {
        final word = ',This is a test.';
        final punctuationCount = textService.punctuationBefore(word);
        expect(punctuationCount, 1);
      });

      test('should handle multiple punctuation marks', () {
        final word = '...This is a test.';
        final punctuationCount = textService.punctuationBefore(word);
        expect(punctuationCount, 3);
      });

      test('should handle no punctuation marks', () {
        final word = 'This is a test.';
        final punctuationCount = textService.punctuationBefore(word);
        expect(punctuationCount, 0);
      });
    });

    group('punctuationAfter', () {
      test('should return the number of punctuation marks after a word', () {
        final word = 'This is a test.';
        final punctuationCount = textService.punctuationAfter(word);
        expect(punctuationCount, 1);
      });

      test('should handle multiple punctuation marks', () {
        final word = 'This is a test...';
        final punctuationCount = textService.punctuationAfter(word);
        expect(punctuationCount, 3);
      });

      test('should handle no punctuation marks', () {
        final word = 'This is a test';
        final punctuationCount = textService.punctuationAfter(word);
        expect(punctuationCount, 0);
      });
    });

    group('lastPos', () {
      test('should return the last position of the words', () {
        final lines = [['This', 'is', 'a', 'test'], ['Another', 'line']];
        final lastPosition = textService.lastPos(lines);
        expect(lastPosition, Pos(1, 1));
      });
    });

    group('wordsToMarks', () {
      test('should create a list of marks for the words', () {
        final lines = [['This', 'is', 'a', 'test'], ['Another', 'line']];
        final marks = textService.wordsToMarks(lines);
        expect(marks, [
          [false, false, false, false],
          [false, false]
        ]);
      });
    });

    group('copyItems', () {
      test('should copy a list of items', () {
        final rows = [['This', 'is', 'a', 'test'], ['Another', 'line']];
        final copiedRows = textService.copyItems(rows);
        expect(copiedRows, [
          ['This', 'is', 'a', 'test'],
          ['Another', 'line']
        ]);
        expect(copiedRows, isNot(same(rows)));
      });
    });

    group('countWordsOfText', () {
      test('should count the number of words in a text', () {
        final text = 'This is a test.';
        final wordCount = textService.countWordsOfText(text);
        expect(wordCount, 4);
      });

      test('should handle empty text', () {
        final text = '';
        final wordCount = textService.countWordsOfText(text);
        expect(wordCount, 0);
      });
    });

    group('countWordsOfRows', () {
      test('should count the number of words in a list of rows', () {
        final rows = [['This', 'is', 'a', 'test'], ['Another', 'line']];
        final wordCount = textService.countWordsOfRows(rows);
        expect(wordCount, 6);
      });

      test('should handle empty rows', () {
        final rows = <List<String>>[];
        final wordCount = textService.countWordsOfRows(rows);
        expect(wordCount, 0);
      });
    });

    group('countMarks', () {
      test('should count the number of marked words', () {
        final marks = [
          [false, true, false, true],
          [true, false]
        ];
        final markCount = textService.countMarks(marks);
        expect(markCount, 3);
      });

      test('should handle empty marks', () {
        final marks = <List<bool>>[];
        final markCount = textService.countMarks(marks);
        expect(markCount, 0);
      });
    });

    group('startsWith', () {
      test('should return true if a word starts with the given letters', () {
        final word = 'This is a test.';
        final letters = 'This';
        final startsWith = textService.startsWith(word, letters);
        expect(startsWith, true);
      });

      test('should return false if a word does not start with the given letters',
          () {
        final word = 'This is a test.';
        final letters = 'Test';
        final startsWith = textService.startsWith(word, letters);
        expect(startsWith, false);
      });

      test('should handle empty letters', () {
        final word = 'This is a test.';
        final letters = '';
        final startsWith = textService.startsWith(word, letters);
        expect(startsWith, false);
      });
    });

    group('beginning', () {
      test('should return the beginning of the text', () {
        final text = 'This is a test. This is another line.';
        final beginning = textService.beginning(text);
        expect(beginning, 'This is a test…');
      });

      test('should handle short text', () {
        final text = 'This is a test.';
        final beginning = textService.beginning(text);
        expect(beginning, 'This is a…');
      });
    });

    group('mark', () {
      test('should mark the word at the given index', () {
        final marked = [
          [false, false, false, false],
          [false, false]
        ];
        textService.mark(2, marked);
        expect(marked, [
          [false, false, true, false],
          [false, false]
        ]);
      });

      test('should handle index out of bounds', () {
        final marked = [
          [false, false, false, false],
          [false, false]
        ];
        textService.mark(6, marked);
        expect(marked, [
          [false, false, false, false],
          [false, false]
        ]);
      });
    });

    group('wordDelimiter', () {
      test('should return the correct word delimiter for English', () {
        final delimiter = textService.wordDelimiter;
        expect(delimiter, TextService.wordDelimiterEn);
      });

      test('should return the correct word delimiter for Chinese', () {
        when(() => currentAccount.language).thenReturn(Locale('zh'));
        final delimiter = textService.wordDelimiter;
        expect(delimiter, TextService.wordDelimiterZh);
      });
    });

    group('referenceDelimiter', () {
      test('should return the correct reference delimiter for English', () {
        final delimiter = textService.referenceDelimiter;
        expect(delimiter, TextService.referenceDelimiterEn);
      });

      test('should return the correct reference delimiter for Chinese', () {
        when(() => currentAccount.language).thenReturn(Locale('zh'));
        final delimiter = textService.referenceDelimiter;
        expect(delimiter, TextService.referenceDelimiterZh);
      });
    });

    group('_languageCode', () {
      test('should return the correct language code', () {
        final languageCode = textService.languageCode;
        expect(languageCode, 'en');
      });
    });

    group('splitMax', () {
      test('should split text into chunks of maximum size', () {
        final text = 'This is a long text. This is another line.';
        final chunks = textService.splitMax(text, 10);
        expect(chunks, [
          'This is a ',
          'long text. ',
          'This is ',
          'another line.'
        ]);
      });

      test('should handle text shorter than maxChunkSize', () {
        final text = 'This is a test.';
        final chunks = textService.splitMax(text, 20);
        expect(chunks, ['This is a test.']);
      });
    });

    group('newText', () {
      test('should return the new text from the next text', () {
        final prev = 'This is a test.';
        final next = 'This is a test. This is another line.';
        final newText = textService.newText(prev, next);
        expect(newText, ['This', 'is', 'another', 'line', '.']);
      });

      test('should handle empty next text', () {
        final prev = 'This is a test.';
        final next = '';
        final newText = textService.newText(prev, next);
        expect(newText, []);
      });
    });

    group('differingPos', () {
      test('should return the position where two strings differ', () {
        final a = 'This is a test.';
        final b = 'This is a test. This is another line.';
        final differingPos = textService.differingPos(a, b);
        expect(differingPos, 17);
      });

      test('should handle identical strings', () {
        final a = 'This is a test.';
        final b = 'This is a test.';
        final differingPos = textService.differingPos(a, b);
        expect(differingPos, a.length);
      });
    });

    group('removeVowels', () {
      test('should remove vowels from a string', () {
        final s = 'This is a test.';
        final result = textService.removeVowels(s);
        expect(result, 'Ths s  tst.');
      });

      test('should handle empty string', () {
        final s = '';
        final result = textService.removeVowels(s);
        expect(result, '');
      });
    });
  });
}