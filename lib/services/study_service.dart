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
        .map((line) => line.split(RegExp(r'\s')))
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
    final repo = _wordRepo(words, pos);
    final options = <String>[];
    final rnd = new Random();
    for (int i = 0; i < PUZZLE_OPTIONS_SIZE - 1 && repo.length > 0; i++) {
      options.add(repo.removeAt(rnd.nextInt(repo.length)));
    }
    final solution = rnd.nextInt(options.length);
    options.insert(solution, words[pos.line][pos.word]);
    return Choice(options, solution);
  }

  Pos advance(List<List<String>> words, Pos pos) {
    if (pos.word < words[pos.line].length - 1) {
      return Pos(pos.line, pos.word + 1);
    } else if (pos.line < words.length - 1) {
      return Pos(pos.line + 1, 0);
    } else {
      throw OutOfWordsException();
    }
  }

  List<String> _wordRepo(List<List<String>> words, Pos pos) {
    final index = words
        .sublist(0, pos.line)
        .fold(0, (count, line) => count + line.length) +
        pos.word;
    return words.expand((items) => items).toList().sublist(index + 1); // todo: fix index, remove duplicates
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
}
