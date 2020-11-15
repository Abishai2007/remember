import 'dart:math';

import 'package:flutter/material.dart';
import 'package:remem_me/utils/const.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

class Verse extends VerseEntity {
  final LocalDate due;
  final Color color;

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
    this.due, // transient
    this.color, // transient
  }) : super(reference, passage,
            source: source,
            topic: topic,
            commit: commit,
            review: review,
            level: level,
            tags: tags,
            id: id);

  Verse.fromEntity(VerseEntity entity, {this.due, this.color})
      : super(entity.reference, entity.passage,
            source: entity.source,
            topic: entity.topic,
            commit: entity.commit,
            review: entity.review,
            level: entity.level,
            tags: entity.tags,
            id: entity.id);

  Verse copyWith({
    // todo: allow null values -> https://medium.com/@julianoaklein/a-better-way-to-copy-a-immutable-object-using-dart-9a92963b3ae2
    String reference,
    String passage,
    String source,
    String topic,
    LocalDate commit,
    LocalDate review,
    int level,
    Map<int, String> tags,
    int id,
    LocalDate due,
    Color color,
    List<String> nullValues = const [],
  }) {
    return Verse(
      reference ?? this.reference,
      passage ?? this.passage,
      source: source ?? (nullValues.contains('source') ? null : this.source),
      topic: topic ?? (nullValues.contains('topic') ? null : this.topic),
      commit: commit ?? (nullValues.contains('commit') ? null : this.commit),
      review: review ?? (nullValues.contains('review') ? null : this.review),
      level: level ?? (nullValues.contains('level') ? null : this.level),
      tags: tags ?? this.tags,
      id: id ?? this.id,
      due: due ?? (nullValues.contains('due') ? null : this.due),
      color: color ?? (nullValues.contains('color') ? null : this.color),
    );
  }
/*
  Verse copyAsNew() {
    return Verse(
      this.reference,
      this.passage,
      source: this.source,
      topic: this.topic,
      commit: null,
      review: null,
      level: null,
      tags: this.tags,
      id: this.id,
    );
  }*/
}
