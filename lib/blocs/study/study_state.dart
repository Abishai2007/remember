import 'package:equatable/equatable.dart';

abstract class StudyState extends Equatable {
  final List<List<String>> lines;

  const StudyState(this.lines);

  @override
  List<Object> get props => [this.lines];

  @override
  String toString() => 'StudyState { lines: $lines }';
}

class Obfuscation extends StudyState {
  final List<List<bool>> obfuscated;
  final List<List<bool>> revealed;

  const Obfuscation(lines, {this.obfuscated, this.revealed}) : super(lines);

  @override
  List<Object> get props => [this.lines];

  Obfuscation copyWith({
    Map<int, int> obfuscated,
    Map<int, int> revealed,
  }) {
    return Obfuscation(
      this.lines,
      obfuscated: obfuscated ?? this.obfuscated,
      revealed: revealed ?? this.revealed,
    );
  }

  @override
  String toString() =>
      'Obfuscation { lines: $lines, obfuscated: $obfuscated, revealed: $revealed }';
}
