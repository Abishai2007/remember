import 'dart:math';

import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

class Verse extends Entity {
  final String reference;
  final String passage;
  final String source;
  final String topic;
  final LocalDate commit;
  final LocalDate review;
  final int level;
  final Map<int, String> tags;

  Verse(
    this.reference,
    this.passage, {
    this.source,
    this.topic,
    this.commit,
    this.review,
    this.level,
    this.tags,
    int id,
  }) : super(id: id);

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

  @override
  List<Object> get props =>
      super.props + [passage, reference, source, topic, commit, review, level];

  @override
  String toString() {
    return 'Verse {  reference: $reference, source: $source, topic: $topic, '
        'passage: ${passage.length > 10 ? passage.replaceRange(10, passage.length, '…') : passage}, '
        'commit: $commit, review: $review, level: $level, id: $id }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'reference': reference,
      'passage': passage,
      'source': source,
      'topic': topic,
      'commit': commit,
      'review': review,
      'level': level,
    });
    return map;
  }

  static Verse fromJson(Map<String, Object> json) {
    return Verse(
      json['reference'] as String,
      json['passage'] as String,
      source: json['source'] as String,
      topic: json['topic'] as String,
      commit: json['commit'] as LocalDate,
      review: json['review'] as LocalDate,
      level: json['level'] as int,
      id: json['id'] as int,
    );
  }
}
