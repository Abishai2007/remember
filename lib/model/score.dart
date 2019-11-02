import 'serializable.dart';

class Score implements Serializable {
  int collectionId, day, score, timestamp;

  Score(this.collectionId, this.day, this.score, this.timestamp);

  @override
  Score.fromDatabaseJson(Map<String, dynamic> data) {
    collectionId = data['collection_id'];
    day = data['day'];
    score = data['score'];
    timestamp = data['timestamp'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "collection_id": collectionId,
        "day": day,
        "score": score,
        "timestamp": timestamp,
      };
}
