import 'entity.dart';

class Collection extends Entity {
  String title, description, label, website, languageRef, languagePsg;
  bool isPublic;

  Collection(
      {this.title,
      this.languageRef,
      this.languagePsg,
      this.label,
      this.description,
      this.website,
      this.isPublic,
      id,
      timestamp,
      isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
    this.isPublic ??= false;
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
    isPublic = data['is_public'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) => {
        "title": title,
        "language_ref": languageRef,
        "language_psg": languagePsg,
        "label": label,
        "description": description,
        "website": website,
        "is_public": !(isPublic ?? false) ? 0 : 1,
        ...super.toDatabaseJson(timestamp: timestamp)
      };
}
