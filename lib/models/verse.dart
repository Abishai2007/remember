// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:remem_me/util.dart';
import 'package:time_machine/time_machine.dart';
import 'package:meta/meta.dart';

@immutable
class Verse {
  final int id, account, level, modified;
  final String reference, source, topic, passage, image, status;
  final LocalDate committed, due, review;
  final List<int> tags;

  Verse(
    this.account,
    this.reference,
    this.passage, {
    this.source = '',
    this.topic = '',
    this.image = '',
    this.status = 'ACTIVE',
    this.committed,
    this.due,
    this.review,
    this.level,
    this.tags,
    int id,
    int modified,
  })  : id = id ?? IdGenerator.next(),
        modified = modified ?? IdGenerator.now();

  Verse copyWith(
      {int id,
      int account,
      int level,
      int modified,
      String reference,
      String source,
      String topic,
      String passage,
      String image,
      String status,
      LocalDate committed,
      LocalDate due,
      LocalDate review,
      List<int> tags}) {
    return Verse(
      account ?? this.account,
      reference ?? this.reference,
      passage ?? this.passage,
      source: source ?? this.source,
      topic: topic ?? this.topic,
      image: image ?? this.image,
      status: status ?? this.status,
      committed: committed ?? this.committed,
      due: due ?? this.due,
      review: review ?? this.review,
      level: level ?? this.level,
      tags: tags ?? this.tags,
      id: id ?? this.id,
      modified: modified ?? this.modified,
    );
  }

  @override
  int get hashCode =>
      account.hashCode ^ reference.hashCode ^ source.hashCode ^ id.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Verse &&
          runtimeType == other.runtimeType &&
          account == other.account &&
          reference == other.reference &&
          source == other.source &&
          id == other.id;

  @override
  String toString() {
    return 'Verse{reference: $reference, source: $source, account: $account, id: $id}';
  }

  Map<String, Object> toJson() {
    return {
      'account': account,
      'reference': reference,
      'passage': passage,
      'source': source,
      'topic': topic,
      'image': image,
      'status': status,
      'committed': committed,
      'due': due,
      'review': review,
      'level': level,
      'tags': tags,
      'id': id,
      'modified': modified,
    };
  }

  static Verse fromJson(Map<String, Object> json) {
    return Verse(
      json['account'] as int,
      json['reference'] as String,
      json['passage'] as String,
      source: json['source'] as String,
      topic: json['topic'] as String,
      image: json['image'] as String,
      status: json['status'] as String,
      committed: json['committed'] as LocalDate,
      due: json['due'] as LocalDate,
      review: json['review'] as LocalDate,
      level: json['level'] as int,
      tags: json['tags'] as List<int>,
      id: json['id'] as int,
      modified: json['modified'] as int,
    );
  }
}
