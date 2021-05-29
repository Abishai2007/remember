import 'dart:math';


class ScoreService {
  static final ScoreService _instance = ScoreService._internal();
  static const OBFUSCATE_BATCH_SIZE = 5;

  factory ScoreService() {
    return _instance;
  }

  ScoreService._internal();

  List<List<bool>> obfuscate(List<List<String>> lines, List<List<bool>> obfuscated) {
    final numWords = _countItems(lines);
    final numObfuscated = _countItems(obfuscated);
    for(var i = 0; i < OBFUSCATE_BATCH_SIZE; i++) {
      final index = Random().nextInt(numWords - numObfuscated);
      _mark(index, obfuscated);
    }
    return [...obfuscated];
  }

  int _countItems(List<List<dynamic>> lines) {
    return lines.fold(0, (count, line) => count + line.length);
  }

  void _mark(int index, List<List<bool>> marked) {
    var current = 0;
    for(var i = 0; i < marked.length; i++) {
      for(var j = 0; j < marked[i].length; j++) {
        if(marked[i][j]) continue;
        if(current == index) marked[i][j] = true;
        return;
      }
    }
  }

}