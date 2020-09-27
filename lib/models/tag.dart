// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:remem_me/util.dart';
import 'package:time_machine/time_machine.dart';
import 'package:meta/meta.dart';

@immutable
class Tag {
  final int id, modified;
  final String text;

  Tag(
    this.text, {
    int id,
    int modified,
  })  : id = id ?? IdGenerator.next(),
        modified = modified ?? IdGenerator.now();

  Tag copyWith({
    int id,
    int modified,
    String text,
  }) {
    return Tag(
      text ?? this.text,
      id: id ?? this.id,
      modified: modified ?? this.modified,
    );
  }

  @override
  int get hashCode =>
      text.hashCode ^ modified.hashCode ^ id.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tag &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          modified == other.modified &&
          id == other.id;

  @override
  String toString() {
    return 'Tag{text: $text, id: $id}';
  }

  Map<String, Object> toJson() {
    return {
      'text': text,
      'id': id,
      'modified': modified,
    };
  }

  static Tag fromJson(Map<String, Object> json) {
    return Tag(
      json['text'] as String,
      id: json['id'] as int,
      modified: json['modified'] as int,
    );
  }
}
