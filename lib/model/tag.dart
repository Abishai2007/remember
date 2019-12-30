import 'entity.dart';

class Tag extends Entity {
  String text;
  int deckId;
  int size;  // transient

  Tag({this.text, this.deckId, id, modified, deleted}) {
    this.id = id;
    this.modified = modified;
    this.deleted = deleted;
  }

  @override
  Tag.fromDatabaseJson(Map<String, dynamic> data): super.fromDatabaseJson(data) {
    text = data['text'];
    deckId = data['deck_id'];
    if(data.containsKey('size')) {
      size = data['size'];
    }
  }

  @override
  Map<String, dynamic> toDatabaseJson({ int modified }) =>
      {"text": text, "deck_id": this.deckId, ...super.toDatabaseJson(modified: modified)};
}
