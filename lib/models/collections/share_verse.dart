import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

import '../models.dart';
import 'collections.dart';

/// A ShareVerse is a verse published by another user
class ShareVerse extends Verse {
  final Publisher publisher;

  ShareVerse(
    super.reference,
    super.passage, {
    required this.publisher,
    super.source,
    super.topic,
    super.image,
    super.id,
  });

  @override
  List<Object?> get props => super.props + [publisher];

  @override
  String toString() {
    return 'ShareVerse { publisher: $publisher, '
        'reference: $reference, passage: $passage, source: $source, '
        'topic: $topic, image: $image, id: $id }';
  }

  static ShareVerse fromJson(Map<String, dynamic> json) {
    return ShareVerse(
      publisher: Publisher.fromJson(json['publisher'] as Map<String, dynamic>),
      json['reference'] as String,
      json['passage'] as String,
      source: json['source'] as String?,
      topic: json['topic'] as String?,
      image: (json['image'] ?? json['safe_image']) as String?,
      id: json['id'] as int?,
    );
  }
}
