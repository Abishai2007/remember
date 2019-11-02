import 'serializable.dart';

class Score implements Serializable {
  int collectionId, day, count, timestamp;

  Score(this.collectionId, this.day, {this.count, this.timestamp});

  @override
  Score.fromDatabaseJson(Map<String, dynamic> data) {
    collectionId = data['collection_id'];
    day = data['day'];
    count = data['score'];
    timestamp = data['timestamp'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "collection_id": collectionId,
        "day": day,
        "score": count,
        "timestamp": timestamp,
      };
}
