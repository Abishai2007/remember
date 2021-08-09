
import '../../repository_core.dart';

class DeckEntity extends Entity {
  final String? name;
  final String? description;
  final String? website;
  final String? image;

  DeckEntity(
      {this.name,
      this.description,
      this.website,
      this.image,
      int? id,
      int? modified,
      bool? deleted})
      : super(id: id, modified: 0, deleted: false);

  DeckEntity copyWith({
    String? name,
    String? description,
    String? website,
    String? image,
    int? id,
    int? modified,
    bool? deleted,
  }) {
    return DeckEntity(
      name: name ?? this.name,
      description: description ?? this.description,
      website: website ?? this.website,
      image: image ?? this.image,
      id: id ?? this.id,
    );
  }

  @override
  List<Object?> get props => super.props + [name, description, website, image];

  @override
  String toString() {
    return 'Deck { name: $name, description: $description, '
        'website: $website, image: $image, '
        'id: $id, modified: $modified, deleted: $deleted }';
  }

  Map<String, Object?> toJson() {
    return {
      'tag': id,
      'name': name,
      'description': description,
      'website': website,
      'image': image,
    };
  }

  static DeckEntity fromJson(Map<String, dynamic> json) {
    return DeckEntity(
      name: json['name'] as String?,
      description: json['description'] as String?,
      website: json['website'] as String?,
      image: json['image'] as String?,
      id: json['tag'] as int?,
    );
  }
}
