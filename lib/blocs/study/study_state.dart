import 'package:equatable/equatable.dart';

class StudyState extends Equatable {
  final List<List<String>> words;

  const StudyState(this.words);

  @override
  List<Object> get props => [this.words];

  @override
  String toString() => 'StudyState { words: $words }';
}


class Obfuscation extends StudyState {
  final List<List<bool>> obfuscated;
  final List<List<bool>> revealed;
  final bool isComplete;

  const Obfuscation(lines,
      {this.obfuscated, this.revealed, this.isComplete = false})
      : super(lines);

  @override
  List<Object> get props =>
      [this.words, this.obfuscated, this.revealed, this.isComplete];

  Obfuscation copyWith({
    List<List<bool>> obfuscated,
    List<List<bool>> revealed,
    bool isComplete,
  }) {
    return Obfuscation(
      this.words,
      obfuscated: obfuscated ?? this.obfuscated,
      revealed: revealed ?? this.revealed,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  String toString() =>
      'Obfuscation { lines: $words, obfuscated: $obfuscated, '
          'revealed: $revealed, isComplete: $isComplete }';
}
