import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/study_service.dart';

class StudyState extends Equatable {
  final Verse verse;
  final List<List<String>> words;

  StudyState(this.verse, [List<List<String>> words])
      : this.words = words ?? StudyService().passageToWords(verse.passage);

  @override
  List<Object> get props => [this.verse, this.words];

  @override
  String toString() => 'StudyState { verse: $verse, words: $words }';
}


class Obfuscation extends StudyState {
  final List<List<bool>> obfuscated;
  final List<List<bool>> revealed;
  final bool isComplete;

  Obfuscation(Verse verse, List<List<String>> words,
      {this.obfuscated, this.revealed, this.isComplete = false})
      : super(verse, words);

  @override
  List<Object> get props =>
      [this.words, this.obfuscated, this.revealed, this.isComplete];

  Obfuscation copyWith({
    List<List<bool>> obfuscated,
    List<List<bool>> revealed,
    bool isComplete,
  }) {
    return Obfuscation(
      this.verse,
      this.words,
      obfuscated: obfuscated ?? this.obfuscated,
      revealed: revealed ?? this.revealed,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  String toString() => 'Obfuscation { lines: $words, obfuscated: $obfuscated, '
      'revealed: $revealed, isComplete: $isComplete }';
}


class Puzzle extends StudyState {
  final bool isComplete;

  Puzzle(Verse verse, List<List<String>> words, {this.isComplete = false})
      : super(verse, words);

  @override
  List<Object> get props => [this.words, this.isComplete];

  Obfuscation copyWith({
    List<List<bool>> obfuscated,
    List<List<bool>> revealed,
    bool isComplete,
  }) {
    return Obfuscation(
      this.verse,
      this.words,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  String toString() => 'Obfuscation { lines: $words, isComplete: $isComplete }';
}
