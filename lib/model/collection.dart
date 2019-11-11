import 'entity.dart';

class Collection extends Entity {
  String title, description, label, website, languageRef, languagePsg;
  bool published;

  Collection(
      {this.title,
      this.languageRef,
      this.languagePsg,
      this.label,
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
  Collection.fromDatabaseJson(Map<String, dynamic> data)
      : super.fromDatabaseJson(data) {
    title = data['title'];
    languageRef = data['language_ref'];
    languagePsg = data['language_psg'];
    label = data['label'];
    description = data['description'];
    website = data['website'];
    published = data['published'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) => {
        "title": title,
        "language_ref": languageRef,
        "language_psg": languagePsg,
        "label": label,
        "description": description,
        "website": website,
        "published": !(published ?? false) ? 0 : 1,
        ...super.toDatabaseJson(timestamp: timestamp)
      };
}
