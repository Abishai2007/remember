import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:repository/repository.dart';

import '../models.dart';
import 'collections.dart';

/// A collection is a deck published by another user
class Collection extends Equatable {
  final int id;
  final String label;
  final String name;
  final String description;
  final String? website;
  final String? image;
  final LocalDate created;
  final int modified;
  final int? size;
  final int? downloads;
  final int subscriberCount;
  final Publisher publisher;
  final List<Verse> verses;

  const Collection(this.id, this.label, this.name,
      {required this.description,
      required this.publisher,
      required this.created,
      required this.modified,
      this.website,
      this.image,
      this.size,
      this.downloads,
      this.subscriberCount = 0,
      this.verses = const []});

  Collection copyWith({
    int? id,
    String? label,
    String? name,
    String? description,
    String? website,
    String? image,
    LocalDate? created,
    int? modified,
    int? size,
    int? downloads,
    int? subscriberCount,
    int? publisher,
    List<Verse>? verses,
  }) {
    return Collection(
      id ?? this.id,
      label ?? this.label,
      name ?? this.name,
      description: description ?? this.description,
      website: website ?? this.website,
      image: image ?? this.image,
      created: created ?? this.created,
      modified: modified ?? this.modified,
      size: size ?? this.size,
      downloads: downloads ?? this.downloads,
      subscriberCount: subscriberCount ?? this.subscriberCount,
      publisher: publisher as Publisher? ?? this.publisher,
      verses: verses ?? this.verses,
    );
  }

  @override
  List<Object?> get props => [
        id,
        label,
        name,
        description,
        website,
        image,
        created,
        modified,
        size,
        downloads,
        subscriberCount,
        publisher,
        verses,
      ];

  @override
  String toString() {
    return 'Collection { id: $id, label: $label, name: $name, description: ${description.length < 10 ? description : description.substring(0, 10)}, '
        'website: $website, image: $image, created: $created, modified: $modified, size: $size, '
        'downloads: $downloads, publisher: $publisher, verses: ${verses.length} }';
  }

  static Collection fromJson(Map<String, dynamic> json) {
    return Collection(
      json['id'] as int,
      json['label'] as String,
      json['name'] as String,
      description: json['description'] as String,
      website: json['website'] as String?,
      image: json['safe_image'] as String?,
      created: json['created'] != null
          ? LocalDate.parse(json['created'] as String)
          : LocalDate(2010, 3, 24),
      modified: json['modified'] as int,
      size: json['size'] as int?,
      downloads: json['downloads'] as int?,
      subscriberCount: json['subscriber_count'] as int? ?? 0,
      publisher: Publisher.fromJson(json['publisher'] as Map<String, dynamic>),
      verses: versesFromJson(json['verses']),
    );
  }

  static List<Verse> versesFromJson(List<dynamic>? json) {
    return json != null
        ? json
            .map((item) => Verse.fromEntity(VerseEntity.fromJson(item)))
            .toList()
        : const [];
  }
}
