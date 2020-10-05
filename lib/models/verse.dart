import 'package:verses_app_core/verses_app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

class Verse extends Equatable {
  final bool complete;
  final String id;
  final String note;
  final String task;

  Verse(
    this.task, {
    this.complete = false,
    String note = '',
    String id,
  })  : this.note = note ?? '',
        this.id = id ?? Uuid().generateV4();

  Verse copyWith({bool complete, String id, String note, String task}) {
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

  VerseEntity toEntity() {
    return VerseEntity(task, id, note, complete);
  }

  static Verse fromEntity(VerseEntity entity) {
    return Verse(
      entity.task,
      complete: entity.complete ?? false,
      note: entity.note,
      id: entity.id ?? Uuid().generateV4(),
    );
  }
}
