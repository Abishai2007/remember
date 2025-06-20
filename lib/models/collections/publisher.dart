import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

class Publisher extends Equatable {
  final int id;
  final String name;
  final Locale language;
  final Locale langRef;
  final bool referenceIncluded;
  final bool topicPreferred;
  final Canon canon;
  final FontType fontType;

  const Publisher(
    this.id,
    this.name, {
    required this.language,
    required this.langRef,
    required this.referenceIncluded,
    required this.topicPreferred,
    required this.canon,
    required this.fontType,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        language,
        langRef,
        referenceIncluded,
        topicPreferred,
        canon,
        fontType
      ];

  @override
  String toString() {
    return 'Collection { id: $id, name: $name, '
        'language: $language, langRef: $langRef, referenceIncluded: $referenceIncluded, '
        'topicPreferred: $topicPreferred, canon: $canon, fontType: $fontType }';
  }

  static Publisher fromJson(Map<String, dynamic> json) {
    return Publisher(
      json['id'] as int,
      json['name'] as String,
      language: TextUtil.toLocale(json['language'] as String),
      langRef: TextUtil.toLocale(json['lang_ref'] as String),
      referenceIncluded: json['reference_included'] as bool,
      topicPreferred: json['topic_preferred'] as bool,
      canon: enumFrom<Canon>(Canon.values, json['canon']),
      fontType: enumFrom<FontType>(FontType.values, json['font_type']),
    );
  }
}
