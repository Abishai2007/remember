import 'package:equatable/equatable.dart';
import 'package:time_machine/time_machine.dart';
import 'package:time_machine/time_machine_text_patterns.dart';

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
  final int account;
  final String accountName;
  final String language;
  final String langRef;
  final verses;

  Collection(this.id, this.name,
      {this.description,
      this.website,
      this.image,
      this.created,
      this.size,
      this.downloads,
      this.account,
      this.accountName,
      this.language,
      this.langRef,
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
    int account,
    String accountName,
    String language,
    String langRef,
  }) {
    return Collection(id ?? this.id, name ?? this.name,
        description: description ?? this.description,
        website: website ?? this.website,
        image: image ?? this.image,
        created: created ?? this.created,
        size: size ?? this.size,
        downloads: downloads ?? this.downloads,
        account: account ?? this.account,
        accountName: accountName ?? this.accountName,
        language: language ?? this.language,
        langRef: langRef ?? this.langRef);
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
        account,
        accountName,
        language,
        langRef,
        verses
      ];

  @override
  String toString() {
    return 'Collection { id: $id, name: $name, description: $description, '
        'website: $website, image: $image, created: $created, size: $size, '
        'downloads: $downloads, account: $account, accountName: $accountName, '
        'language: $language, langRef: $langRef }';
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
      account: json['account'] as int,
      accountName: json['accountName'] as String,
      language: json['language'] as String,
      langRef: json['langRef'] as String,
    );
  }
}
