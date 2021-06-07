import 'dart:math';

import 'package:remem_me/models/study/advance_exception.dart';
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
        .split('\n')
        .map((line) => line.split(RegExp(r'\s+')))
        .toList();
  }

  List<List<bool>> wordsToMarks(List<List<String>> words) {
    final List<List<bool>> marks = [];
    for (var i = 0; i < words.length; i++) {
      final line = <bool>[];
      for (var j = 0; j < words[i].length; j++) {
        line.add(false);
      }
      marks.add(line);
    }
    return marks;
  }

  List<List<bool>> obfuscate(
      List<List<String>> words, List<List<bool>> obfuscated) {
    final numWords = countWords(words);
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

  Choice puzzle(List<List<String>> words, Pos pos) {
    var repo = _wordRepo(words, pos);
    final optionSet = <String>{};
    // add the correct word as option
    final correctWord = _strip(words[pos.line][pos.word]);
    optionSet.add(correctWord);
    final rnd = new Random();
    // build repo from remaining words
    while (optionSet.length < PUZZLE_OPTIONS_SIZE && repo.length > 0) {
      optionSet.add(repo.removeAt(rnd.nextInt(repo.length)));
    }
    // add some earlier words if necessary
    int missing = PUZZLE_OPTIONS_SIZE - optionSet.length;
    if (missing > 0) {
      repo = _wordRepo(words, Pos(0, 0));
      while (optionSet.length < PUZZLE_OPTIONS_SIZE && repo.length > 0) {
        optionSet.add(repo.removeAt(rnd.nextInt(repo.length)));
      }
    }
    // randomize the options' order
    final options = optionSet.toList();
    options.sort((a, b) => Random().nextInt(2) * 2 - 1);
    // find the index of the correct word
    var solution = options.indexOf(correctWord);
    return Choice(options, solution);
  }

  Pos advanceByWord(List<List<String>> words, Pos pos) {
    if(pos == null) {
      return Pos(0,0);
    } else if (pos.word < words[pos.line].length - 1) {
      return Pos(pos.line, pos.word + 1);
    } else if (pos.line < words.length - 1) {
      return Pos(pos.line + 1, 0);
    } else {
      throw OutOfWordsException();
    }
  }

  Pos advanceByLine(List<List<String>> words, Pos pos) {
    if(pos == null) {
      return Pos(0, words[0].length - 1);
    } else if(pos.word < words[pos.line].length - 1) {
      return Pos(pos.line, words[pos.line].length - 1);
    } else if(pos.line < words.length - 1) {
      return Pos(pos.line + 1, pos.word);
    } else {
      throw OutOfWordsException();
    }
  }

  Pos retract(List<List<String>> words, Pos pos) {
    if(pos == Pos(0,0)) {
      return null;
    } else if (pos.word > 0) {
      return Pos(pos.line, pos.word - 1);
    } else if (pos.line > 0) {
      return Pos(pos.line - 1, words[pos.line - 1].length);
    } else {
      throw OutOfWordsException();
    }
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
    return word.toLowerCase()
        .replaceAll(RegExp(r'^\p{P}+', unicode: true), '')
        .replaceAll(RegExp(r'\p{P}+$', unicode: true), '');
  }
}
