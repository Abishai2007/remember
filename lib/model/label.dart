import 'entity.dart';

class Label extends Entity {
  String text;
  int collectionId;
  int size;  // transient

  Label({this.text, this.collectionId, id, timestamp, deleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.deleted = deleted;
  }

  @override
  Label.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    text = data['text'];
    collectionId = data['collection_id'];
    if(data.containsKey('size')) {
      size = data['size'];
    }
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) =>
      {"text": text, "collection_id": this.collectionId, ...super.toDatabaseJson(timestamp: timestamp)};
}
