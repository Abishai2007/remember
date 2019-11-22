import 'serializable.dart';

class Score implements Serializable {
  int deckId, day, sum, timestamp;

  Score(this.deckId, this.day, {this.sum, this.timestamp});

  @override
  Score.fromDatabaseJson(Map<String, dynamic> data) {
    deckId = data['deck_id'];
    day = data['day'];
    sum = data['sum'];
    timestamp = data['timestamp'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "deck_id": deckId,
        "day": day,
        "sum": sum,
        "timestamp": timestamp,
      };
}
