import 'dart:math';

class StudyService {
  static final StudyService _instance = StudyService._internal();
  static const OBFUSCATE_BATCH_SIZE = 5;

  factory StudyService() {
    return _instance;
  }

  StudyService._internal();

  List<List<String>> passageToLines(String passage) {
    return passage
        .split('\n')
        .map((line) => line.split(RegExp(r'\s')))
        .toList();
  }

  List<List<bool>> linesToMarked(List<List<String>> lines) {
    final List<List<bool>> marked = [];
    for (var i = 0; i < lines.length; i++) {
      final line = <bool>[];
      for (var j = 0; j < lines[i].length; j++) {
        line.add(false);
      }
      marked.add(line);
    }
    return marked;
  }

  List<List<bool>> obfuscate(
      List<List<String>> lines, List<List<bool>> obfuscated) {
    final numWords = _countWords(lines);
    final numObfuscated = _countMarks(obfuscated);
    for (var i = 0; i < OBFUSCATE_BATCH_SIZE; i++) {
      final index = Random().nextInt(numWords - numObfuscated - i);
      _mark(index, obfuscated);
    }
    return [...obfuscated];
  }

  int _countWords(List<List<dynamic>> lines) {
    return lines.fold(0, (count, line) => count + line.length);
  }

  int _countMarks(List<List<dynamic>> lines) {
    return lines.fold(
        0,
        (count, line) =>
            count + line.fold(0, (count, mark) => mark ? count + 1 : count));
  }

  void _mark(int index, List<List<bool>> marked) {
    var current = 0;
    for (var i = 0; i < marked.length; i++) {
      for (var j = 0; j < marked[i].length; j++) {
        if (marked[i][j]) continue;  // not counting 'true'
        if (current == index) {
          marked[i][j] = true;
          return;
        }
        current += 1;
      }
    }
  }
}
