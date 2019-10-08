import 'entity.dart';

class Collection extends Entity {
  String title, description, label, website, languageRef, languagePsg;
  bool isPublic;

  Collection(
      {this.title,
      this.label,
      this.description,
      this.website,
      this.languageRef,
      this.languagePsg,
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
    label = data['label'];
    description = data['description'];
    website = data['website'];
    languageRef = data['language_ref'];
    languagePsg = data['language_psg'];
    isPublic = data['is_public'] != 0;
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "title": title,
        "label": label,
        "description": description,
        "website": website,
        "language_ref": languageRef,
        "language_psg": languagePsg,
        "is_public": !(isPublic ?? false) ? 0 : 1,
        ...super.toDatabaseJson()
      };
}
