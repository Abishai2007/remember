import 'serializable.dart';

class Score implements Serializable {
  int collectionId, day, sum, timestamp;

  Score(this.collectionId, this.day, {this.sum, this.timestamp});

  @override
  Score.fromDatabaseJson(Map<String, dynamic> data) {
    collectionId = data['collection_id'];
    day = data['day'];
    sum = data['sum'];
    timestamp = data['timestamp'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "collection_id": collectionId,
        "day": day,
        "sum": sum,
        "timestamp": timestamp,
      };
}
