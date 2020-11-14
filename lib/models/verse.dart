import 'dart:math';

import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

class Verse extends VerseEntity {
  Verse(
    String reference,
    String passage, {
    String source,
    String topic,
    LocalDate commit,
    LocalDate review,
    int level,
    Map<int, String> tags,
    int id,
  }) : super(reference, passage,
            source: source,
            topic: topic,
            commit: commit,
            review: review,
            level: level,
            tags: tags,
            id: id);


  Verse.fromEntity(VerseEntity entity) : super(entity.reference, entity.passage,
  source: entity.source,
  topic: entity.topic,
  commit: entity.commit,
  review: entity.review,
  level: entity.level,
  tags: entity.tags,
  id: entity.id);


  Verse copyWith({  // todo: allow null values -> https://medium.com/@julianoaklein/a-better-way-to-copy-a-immutable-object-using-dart-9a92963b3ae2
    String reference,
    String passage,
    String source,
    String topic,
    LocalDate commit,
    LocalDate review,
    int level,
    Map<int, String> tags,
    int id,
  }) {
    return Verse(
      reference ?? this.reference,
      passage ?? this.passage,
      source: source ?? this.source,
      topic: topic ?? this.topic,
      commit: commit ?? this.commit,
      review: review ?? this.review,
      level: level ?? this.level,
      tags: tags ?? this.tags,
      id: id ?? this.id,
    );
  }


  Verse copyAsNew() {
    return Verse(this.reference, this.passage,
      source: this.source,
      topic: this.topic,
      commit: null,
      review: null,
      level: null,
      tags: this.tags,
      id: this.id,
    );
  }

}
