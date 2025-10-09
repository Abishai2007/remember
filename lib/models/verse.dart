import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';

part 'verse.g.dart';

@HiveType(typeId: 10)
class Verse extends VerseEntity {
  static final _log = Logger('Verse');
  @HiveField(20)
  final LocalDate? due;
  @HiveField(21)
  final Color? color;
  @HiveField(22)
  final int? rank; // canonical order index

  Verse(
    super.reference,
    super.passage, {
    super.source,
    super.topic,
    super.image,
    super.commit,
    super.review,
    super.level,
    super.tags,
    super.shared,
    super.wordCount,
    super.originId,
    super.originRefreshed,
    super.accountId,
    super.id,
    super.modified,
    super.modifiedBy,
    super.deleted,
    this.due, // transient
    this.color, // transient
    this.rank, // transient
  });

  Verse.fromEntity(VerseEntity entity,
      {this.due, this.color, this.rank = 0, int? modifiedBy})
      : super(
          entity.reference ?? (() {
            _log.warning('VerseEntity.reference is null for entity: ${entity.id}');
            return '';
          })(),
          entity.passage ?? (() {
            _log.warning('VerseEntity.passage is null for entity: ${entity.id}');
            return '';
          })(),
            source: entity.source,
            topic: entity.topic,
            image: entity.image,
            commit: entity.commit,
            review: entity.review,
            level: entity.level,
            tags: entity.tags,
            shared: entity.shared,
            wordCount: entity.wordCount,
            originId: entity.originId,
            originRefreshed: entity.originRefreshed,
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
      shared: shared,
      wordCount: wordCount,
      originId: originId,
      originRefreshed: originRefreshed,
      accountId: accountId,
      id: id,
      modified: modified,
      modifiedBy: modifiedBy,
      deleted: deleted);

  @override
  List<Object?> get props => super.props + [rank, due];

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
    LocalDate? shared,
    int? wordCount,
    int? originId,
    int? originRefreshed,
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
      shared: shared ?? (nullValues.contains('shared') ? null : this.shared),
      wordCount: wordCount ?? this.wordCount,
      originId: originId ?? (nullValues.contains('originId') ? null : this.originId),
      originRefreshed: originRefreshed ?? (nullValues.contains('originRefreshed') ? null : this.originRefreshed),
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
        'commit: $commit, review: $review, level: $level, tags: $tags, shared: $shared, '
        'account: $accountId, id: $id, modified: $modified, '
        'modifiedBy: $modifiedBy, deleted: $deleted, rank: $rank, due: $due }';
  }
}
