import 'entity.dart';

class Label extends Entity {
  String text;
  int deckId;
  int size;  // transient

  Label({this.text, this.deckId, id, timestamp, deleted}) {
    this.id = id;
    this.timestamp = timestamp;
    this.deleted = deleted;
  }

  @override
  Label.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    text = data['text'];
    deckId = data['deck_id'];
    if(data.containsKey('size')) {
      size = data['size'];
    }
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int timestamp }) =>
      {"text": text, "deck_id": this.deckId, ...super.toDatabaseJson(timestamp: timestamp)};
}
