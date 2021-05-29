import 'package:equatable/equatable.dart';
import '../../models/box.dart';

abstract class StudyEvent extends Equatable {
  const StudyEvent();
}

class StudyUpdated extends StudyEvent {
  final Box study;

  const StudyUpdated(this.study);

  @override
  List<Object> get props => [study];

  @override
  String toString() => 'StudyUpdated { study: $study }';
}
