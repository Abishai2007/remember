import 'entity.dart';

class Collection extends Entity {
  String name, description, label, website, language;
  bool isPublished;

  //When using curly braces { } we note dart that
  //the parameters are optional
  Collection(
      {this.name,
      this.description,
      this.label,
      this.website,
      this.language,
      this.isPublished,
      id,
      timestamp,
      isDeleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.isDeleted = isDeleted;
  }

  @override
  Collection.fromDatabaseJson(Map<String, dynamic> data) : super.fromDatabaseJson(data) {
    name = data['name'];
    description = data['description'];
    label = data['label'];
    website = data['website'];
    language = data['language'];
    isPublished = data['published'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        //This will be used to convert Verse objects that
        //are to be stored into the database in a form of JSON
        "name": name,
        "description": description,
        "label": label,
        "website": website,
        "language": language,
        "id": id,
        "published": isPublished,
        ...super.toDatabaseJson()
      };
}
