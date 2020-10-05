import 'package:moor/moor.dart';

class Scores extends Table {
  TextColumn get deckId => text().customConstraint('REFERENCES decks(id)')();

  IntColumn get day => integer()();

  IntColumn get sum => integer()();

  IntColumn get modified => integer()();

  @override
  Set<Column> get primaryKey => {deckId, day};

  @override
  bool get withoutRowId => true;
}
