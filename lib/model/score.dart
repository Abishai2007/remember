import 'serializable.dart';

class Score implements Serializable {
  int deckId, day, sum, modified;

  Score(this.deckId, this.day, {this.sum, this.modified});

  @override
  Score.fromDatabaseJson(Map<String, dynamic> data) {
    deckId = data['deck_id'];
    day = data['day'];
    sum = data['sum'];
    modified = data['modified'];
  }

  @override
  Map<String, dynamic> toDatabaseJson() => {
        "deck_id": deckId,
        "day": day,
        "sum": sum,
        "modified": modified,
      };
}
