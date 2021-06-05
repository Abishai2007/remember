class Choice {
  final List<String> options;
  final int solution;

  Choice(this.options, this.solution);

  @override
  List<Object> get props => [this.options, this.solution];

  @override
  String toString() => 'Choice { options: $options, solution: $solution }';
}