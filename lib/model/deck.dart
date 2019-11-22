import 'entity.dart';

class Deck extends Entity {
  String title, description, tag, website, languageRef, languagePsg;
  bool published;

  Deck(
      {this.title,
      this.languageRef,
      this.languagePsg,
      this.tag,
      this.description,
      this.website,
      this.published,
      id,
      timestamp,
      deleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.deleted = deleted;
    this.published ??= false;
  }

  @override
  Deck.fromDatabaseJson(Map<String, dynamic> data)
      : super.fromDatabaseJson(data) {
    title = data['title'];
    languageRef = data['language_ref'];
    languagePsg = data['language_psg'];
    tag = data['tag'];
    description = data['description'];
    website = data['website'];
    published = data['published'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) => {
        "title": title,
        "language_ref": languageRef,
        "language_psg": languagePsg,
        "tag": tag,
        "description": description,
        "website": website,
        "published": !(published ?? false) ? 0 : 1,
        ...super.toDatabaseJson(timestamp: timestamp)
      };
}
