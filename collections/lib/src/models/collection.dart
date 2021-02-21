import 'package:equatable/equatable.dart';
import 'package:time_machine/time_machine.dart';
import 'package:time_machine/time_machine_text_patterns.dart';

import 'publisher.dart';

/// A collection is a deck published by another user
class Collection extends Equatable {
  final int id;
  final String name;
  final String description;
  final String website;
  final String image;
  final LocalDate created;
  final int size;
  final int downloads;
  final Publisher publisher;
  final verses;  // todo: omit or type

  Collection(this.id, this.name,
      {this.description,
      this.website,
      this.image,
      this.created,
      this.size,
      this.downloads,
      this.publisher,
      this.verses});

  Collection copyWith({
    int id,
    String name,
    String description,
    String website,
    String image,
    LocalDate created,
    int size,
    int downloads,
    int publisher,
    dynamic verses,
  }) {
    return Collection(id ?? this.id, name ?? this.name,
        description: description ?? this.description,
        website: website ?? this.website,
        image: image ?? this.image,
        created: created ?? this.created,
        size: size ?? this.size,
        downloads: downloads ?? this.downloads,
        publisher: publisher ?? this.publisher,
        verses: verses ?? this.verses);
  }

  @override
  List<Object> get props => [
        id,
        name,
        description,
        website,
        image,
        created,
        size,
        downloads,
        publisher,
        verses
      ];

  @override
  String toString() {
    return 'Collection { id: $id, name: $name, description: $description, '
        'website: $website, image: $image, created: $created, size: $size, '
        'downloads: $downloads, account: $publisher, verses: $verses }';
  }

  static Collection fromJson(Map<String, Object> json) {
    return Collection(
      json['id'] as int,
      json['name'] as String,
      description: json['description'] as String,
      website: json['website'] as String,
      image: json['image'] as String,
      created: json['created'] != null
          ? LocalDatePattern.iso.parse(json['created']).value
          : null,
      size: json['size'] as int,
      downloads: json['downloads'] as int,
      publisher: Publisher.fromJson(json['publisher']),
    );
  }
}
