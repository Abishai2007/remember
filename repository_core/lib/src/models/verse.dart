import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/src/util.dart';

class Verse extends Equatable {
  final bool complete;
  final int id;
  final String note;
  final String task;

  Verse(
    this.task, {
    this.complete = false,
    String note = '',
    int id,
  })  : this.note = note ?? '',
        this.id = id ?? IdGenerator.next();

  Verse copyWith({bool complete, int id, String note, String task}) {
    return Verse(
      task ?? this.task,
      complete: complete ?? this.complete,
      id: id ?? this.id,
      note: note ?? this.note,
    );
  }

  @override
  List<Object> get props => [complete, id, note, task];

  @override
  String toString() {
    return 'Verse { complete: $complete, task: $task, note: $note, id: $id }';
  }

  Map<String, Object> toJson() {
    return {
      'complete': complete,
      'task': task,
      'note': note,
      'id': id,
    };
  }

  static Verse fromJson(Map<String, Object> json) {
    return Verse(
      json['task'] as String,
      id: json['id'] as int,
      note: json['note'] as String,
      complete: json['complete'] as bool,
    );
  }
}
