import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

part 'verse.g.dart';

@HiveType(typeId: 10)
class Verse extends VerseEntity {
  @HiveField(20)
  final LocalDate? due;
  @HiveField(21)
  final Color? color;
  @HiveField(22)
  final int? rank; // canonical order index

  Verse(
    String reference,
    String passage, {
    String? source,
    String? topic,
    String? image,
    LocalDate? commit,
    LocalDate? review,
    int level = -1,
    Map<int, String?> tags = const {},
    int? accountId,
    int? id,
    int? modified,
    int? modifiedBy,
    bool? deleted,
    this.due, // transient
    this.color, // transient
    this.rank, // transient
  }) : super(reference, passage,
            source: source,
            topic: topic,
            image: image,
            commit: commit,
            review: review,
            level: level,
            tags: tags,
            accountId: accountId,
            id: id,
            modified: modified,
            modifiedBy: modifiedBy,
            deleted: deleted);

  Verse.fromEntity(VerseEntity entity, {this.due, this.color, this.rank = 0, int? modifiedBy})
      : super(entity.reference, entity.passage,
            source: entity.source,
            topic: entity.topic,
            image: entity.image,
            commit: entity.commit,
            review: entity.review,
            level: entity.level,
            tags: entity.tags,
            accountId: entity.accountId,
            id: entity.id,
            modified: entity.modified,
            modifiedBy: modifiedBy ?? entity.modifiedBy,
            deleted: entity.deleted);

  VerseEntity toEntity() => VerseEntity(reference, passage,
      source: source,
      topic: topic,
      image: image,
      commit: commit,
      review: review,
      level: level,
      tags: tags,
      accountId: accountId,
      id: id,
      modified: modified,
      modifiedBy: modifiedBy,
      deleted: deleted);

  @override
  List<Object?> get props =>
      super.props + [ rank, due ];

  @override
  Verse copyWith({
    // todo: allow null values -> https://medium.com/@julianoaklein/a-better-way-to-copy-a-immutable-object-using-dart-9a92963b3ae2
    String? reference,
    String? passage,
    String? source,
    String? topic,
    String? image,
    LocalDate? commit,
    LocalDate? review,
    int? level,
    Map<int, String?>? tags,
    int? accountId,
    int? id,
    int? modified,
    int? modifiedBy,
    bool? deleted,
    LocalDate? due,
    Color? color,
    int? rank,
    List<String> nullValues = const [],
  }) {
    return Verse(
      reference ?? this.reference,
      passage ?? this.passage,
      source: source ?? (nullValues.contains('source') ? null : this.source),
      topic: topic ?? (nullValues.contains('topic') ? null : this.topic),
      image: image ?? (nullValues.contains('image') ? null : this.image),
      commit: commit ?? (nullValues.contains('commit') ? null : this.commit),
      review: review ?? (nullValues.contains('review') ? null : this.review),
      level: level ?? this.level,
      tags: tags ?? this.tags,
      accountId: accountId ?? this.accountId,
      id: id ?? this.id,
      modified: modified ?? this.modified,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      due: due ?? (nullValues.contains('due') ? null : this.due),
      color: color ?? (nullValues.contains('color') ? null : this.color),
      rank: rank ?? this.rank,
    );
  }

  @override
  String toString() {
    return 'Verse {  reference: $reference, source: $source, topic: $topic, image: $image, '
        'passage: ${passage.length > 10 ? passage.replaceRange(10, passage.length, '…') : passage}, '
        'commit: $commit, review: $review, level: $level, tags: $tags, '
        'account: $accountId, id: $id, modified: $modified, '
        'modifiedBy: $modifiedBy, deleted: $deleted, rank: $rank, due: $due }';
  }
}
