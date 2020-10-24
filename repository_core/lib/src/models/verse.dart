import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_core/src/services/id_generator.dart';
import 'package:time_machine/time_machine.dart';

class Verse extends Entity {
  final String reference;
  final String passage;
  final String source;
  final String topic;
  final LocalDate commit;
  final LocalDate review;
  final int level;

  Verse(
    this.reference,
    this.passage, {
    this.source,
    this.topic,
    this.commit,
    this.review,
    this.level,
    int id,
  }) : super(id: id);

  Verse copyWith({
    String reference,
    String passage,
    String source,
    String topic,
    LocalDate commit,
    LocalDate due,
    LocalDate review,
    int level,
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
      id: id ?? this.id,
    );
  }

  get due {
    if(review != null) {
      return review.addDays(2);
    } else {
      return commit;
    }
  }

  @override
  List<Object> get props => super.props + [passage, reference, source, topic, commit, review, level];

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
      'due': due,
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
