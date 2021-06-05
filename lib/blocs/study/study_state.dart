import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/services/study_service.dart';

class StudyState extends Equatable {
  final Verse verse;
  final List<List<String>> words;
  final Pos pos;

  StudyState(this.verse, {List<List<String>> words, this.pos})
      : this.words = words ?? StudyService().passageToWords(verse.passage);

  @override
  List<Object> get props => [this.words, this.pos];

  @override
  String toString() => 'StudyState { verse: $verse, words: $words }';
}

class Obfuscation extends StudyState {
  final List<List<bool>> obfuscated;
  final List<List<bool>> revealed;
  final bool isComplete;
  final pos = null;

  Obfuscation(Verse verse, List<List<String>> words,
      {this.obfuscated, this.revealed, this.isComplete = false})
      : super(verse, words: words);

  @override
  List<Object> get props =>
      super.props + [this.obfuscated, this.revealed, this.isComplete];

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
  String toString() => 'Obfuscation { words: $words, pos: $pos, '
      'obfuscated: $obfuscated, revealed: $revealed, isComplete: $isComplete }';
}

class Puzzle extends StudyState {
  final bool isComplete;
  final Choice choice;

  Puzzle(Verse verse,
      {List<List<String>> words,
      Pos pos,
      this.choice,
      this.isComplete = false})
      : super(verse, words: words, pos: pos);

  @override
  List<Object> get props =>
      super.props + [this.choice, this.isComplete];

  Puzzle copyWith({
    Pos pos,
    Choice choice,
  }) {
    return Puzzle(
      this.verse,
      words: this.words,
      pos: pos ?? this.pos,
      choice: choice ?? this.choice,
    );
  }

  @override
  String toString() => 'Puzzle { words: $words, pos: $pos, choice: $choice, '
      'isComplete: $isComplete }';
}
