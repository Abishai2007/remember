import 'dart:math';

import 'package:remem_me/models/study/out_of_words_exception.dart';
import 'package:remem_me/models/study/study.dart';

class StudyService {
  static final StudyService _instance = StudyService._internal();
  static const OBFUSCATE_BATCH_SIZE = 5;
  static const PUZZLE_OPTIONS_SIZE = 5;

  factory StudyService() {
    return _instance;
  }

  StudyService._internal();

  List<List<String>> passageToWords(String passage) {
    return passage
        .split(RegExp(r'\n+'))
        .map((line) =>
            // (?<!y)x   negative lookbehind
            // x(?!y)    negative lookahead
            // \p{P}     any kind of punctuation character
            line.trim().split(RegExp(r'(?<!^\p{P})\s+(?!\p{P}+(\s+|$))',
                unicode: true)))
        .toList();
  }

  Pos lastPos(List<List<String>> lines) {
    return Pos(lines.length - 1, lines[lines.length - 1].length - 1);
  }

  List<List<bool>> wordsToMarks(List<List<String>> lines) {
    final List<List<bool>> marks = [];
    for (var i = 0; i < lines.length; i++) {
      final line = <bool>[];
      for (var j = 0; j < lines[i].length; j++) {
        line.add(false);
      }
      marks.add(line);
    }
    return marks;
  }

  List<List<bool>> obfuscate(
      List<List<String>> lines, List<List<bool>> obfuscated) {
    final numWords = countWords(lines);
    final numObfuscated = countMarks(obfuscated);
    final result = _copyItems<bool>(obfuscated);
    for (var i = 0;
        i < OBFUSCATE_BATCH_SIZE && i < numWords - numObfuscated;
        i++) {
      final index = Random().nextInt(numWords - numObfuscated - i);
      _mark(index, result);
    }
    return result;
  }

  List<List<bool>> reveal(List<List<bool>> revealed, Pos pos) {
    final result = _copyItems(revealed);
    result[pos.line][pos.word] = true;
    return result;
  }

  Choice puzzle(List<List<String>> lines, Pos pos) {
    var repo = _wordRepo(lines, pos);
    final optionSet = <String>{};
    // add the correct word as option
    final correctWord = _strip(lines[pos.line][pos.word]);
    optionSet.add(correctWord);
    final rnd = new Random();
    // build repo from remaining words
    while (optionSet.length < PUZZLE_OPTIONS_SIZE && repo.length > 0) {
      optionSet.add(repo.removeAt(rnd.nextInt(repo.length)));
    }
    // add some earlier words if necessary
    int missing = PUZZLE_OPTIONS_SIZE - optionSet.length;
    if (missing > 0) {
      repo = _wordRepo(lines, Pos(0, 0));
      while (optionSet.length < PUZZLE_OPTIONS_SIZE && repo.length > 0) {
        optionSet.add(repo.removeAt(rnd.nextInt(repo.length)));
      }
    }
    // randomize the options' order
    final options = optionSet.toList();
    options.shuffle();
    // find the index of the correct word
    var solution = options.indexOf(correctWord);
    return Choice(options, solution);
  }

  Pos advanceByWord(List<List<String>> lines, Pos pos) {
    final i = pos.line, j = pos.word;
    if (j < lines[i].length - 1) return Pos(i, j + 1);
    if (i < lines.length - 1) return Pos(i + 1, 0);
    throw OutOfWordsException();
  }

  Pos advanceByLine(List<List<String>> lines, Pos pos) {
    final i = pos.line, j = pos.word;
    if (j < lines[i].length - 1) return Pos(i, lines[i].length - 1);
    if (i < lines.length - 1) return Pos(i + 1, lines[i + 1].length - 1);
    throw OutOfWordsException();
  }

  Pos lookAhead(List<List<String>> lines, Pos pos) {
    final i = pos.line, j = pos.word;
    if (j < lines[i].length - 1) return Pos(i, lines[i].length - 1);
    if (i < lines.length - 1) return Pos(i + 1, lines[i + 1].length - 1);
    throw OutOfWordsException();
  }

  Pos retractWord(List<List<String>> words, Pos pos) {
    final i = pos.line, j = pos.word;
    if (i == 0 && j <= 0) return Pos(0, -1);
    if (j > 0) return Pos(i, j - 1);
    if (i > 0) return Pos(i - 1, words[i - 1].length - 1);
    throw OutOfWordsException();
  }

  Pos retractLine(List<List<String>> words, Pos pos) {
    final i = pos.line, j = pos.word;
    if (i == 0) return Pos(0, -1);
    if (i > 0) return Pos(i - 1, words[i - 1].length - 1);
    throw OutOfWordsException();
  }

  List<String> _wordRepo(List<List<String>> words, Pos pos) {
    final index = words
            .sublist(0, pos.line)
            .fold(0, (count, line) => count + line.length) +
        pos.word;
    return index < words.length
        ? words
            .expand((items) => items)
            .map((word) => _strip(word))
            .toList()
            .sublist(index + 1)
            .toSet()
            .toList()
        : [];
  }

  List<List<T>> _copyItems<T>(List<List<T>> rows) {
    return rows.map((row) => [...row]).toList();
  }

  int countWords(List<List<String>> rows) {
    return rows.fold(0, (count, row) => count + row.length);
  }

  int countMarks(List<List<bool>> rows) {
    return rows.fold(
        0,
        (count, line) =>
            count + line.fold(0, (count, mark) => mark ? count + 1 : count));
  }

  bool startsWith(String word, String letters) {
    return letters.length > 0 &&
        word.toLowerCase().startsWith(letters.toLowerCase());
  }

  void _mark(int index, List<List<bool>> marked) {
    var current = 0;
    for (var i = 0; i < marked.length; i++) {
      for (var j = 0; j < marked[i].length; j++) {
        if (marked[i][j]) continue; // not counting 'true'
        if (current == index) {
          marked[i][j] = true;
          return;
        }
        current += 1;
      }
    }
  }

  String _strip(String word) {
    return word
        .toLowerCase()
        .replaceAll(RegExp(r'^\p{P}+', unicode: true), '')
        .replaceAll(RegExp(r'\p{P}+$', unicode: true), '');
  }

  int punctuationBefore(String word) {
    return RegExp(r'^\p{P}+', unicode: true)
            .firstMatch(word)
            ?.group(0)
            ?.length ??
        0;
  }

  int punctuationAfter(String word) {
    return RegExp(r'\p{P}+$', unicode: true)
            .firstMatch(word)
            ?.group(0)
            ?.length ??
        0;
  }
}
