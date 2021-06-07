import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/services/study_service.dart';

class StudyState extends Equatable {
  final Verse verse;
  final List<List<String>> words;
  final Pos pos;
  final bool isComplete;

  StudyState(this.verse, {List<List<String>> words, this.pos, bool isComplete})
      : this.words = words ?? StudyService().passageToWords(verse.passage),
        this.isComplete = isComplete ?? false;

  @override
  List<Object> get props => [this.words, this.pos, this.isComplete];

  @override
  String toString() =>
      'StudyState { verse: $verse, words: $words, isComplete: $isComplete }';
}

class Obfuscation extends StudyState {
  final List<List<bool>> obfuscated;
  final List<List<bool>> revealed;
  final pos = null;

  Obfuscation(Verse verse, List<List<String>> words,
      {this.obfuscated, this.revealed, bool isComplete})
      : super(verse, words: words, isComplete: isComplete);

  @override
  List<Object> get props => super.props + [this.obfuscated, this.revealed];

  Obfuscation copyWith({
    bool isComplete,
    List<List<bool>> obfuscated,
    List<List<bool>> revealed,
  }) {
    return Obfuscation(
      this.verse,
      this.words,
      isComplete: isComplete ?? this.isComplete,
      obfuscated: obfuscated ?? this.obfuscated,
      revealed: revealed ?? this.revealed,
    );
  }

  @override
  String toString() => 'Obfuscation { words: $words, pos: $pos, '
      'obfuscated: $obfuscated, revealed: $revealed, isComplete: $isComplete }';
}

class Puzzle extends StudyState {
  final Choice choice;

  Puzzle(
    Verse verse, {
    List<List<String>> words,
    Pos pos,
    bool isComplete,
    this.choice,
  }) : super(verse, words: words, pos: pos, isComplete: isComplete);

  @override
  List<Object> get props => super.props + [this.choice];

  Puzzle copyWith({
    Pos pos,
    bool isComplete,
    Choice choice,
  }) {
    return Puzzle(
      this.verse,
      words: this.words,
      isComplete: isComplete ?? this.isComplete,
      pos: pos ?? this.pos,
      choice: choice ?? this.choice,
    );
  }

  @override
  String toString() => 'Puzzle { words: $words, pos: $pos, choice: $choice, '
      'isComplete: $isComplete }';
}

class LineUp extends StudyState {
  final Pos revealed;

  LineUp(
    Verse verse, {
    List<List<String>> words,
    Pos pos,
    bool isComplete,
    this.revealed,
  }) : super(verse, words: words, pos: pos, isComplete: isComplete);

  @override
  List<Object> get props => super.props + [this.revealed];

  LineUp copyWith({
    Pos pos,
    bool isComplete,
    Pos revealed,
  }) {
    return LineUp(
      this.verse,
      words: this.words,
      isComplete: isComplete ?? this.isComplete,
      pos: pos ?? this.pos,
      revealed: revealed ?? this.revealed,
    );
  }

  @override
  String toString() => 'LineUp { words: $words, pos: $pos, '
      'isComplete: $isComplete, revealed: $revealed }';
}
