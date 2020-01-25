import 'package:moor/moor.dart';

class Verses extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get reference => text()();

  TextColumn get source => text().nullable()();

  TextColumn get topic => text().nullable()();

  TextColumn get image => text().nullable()();

  TextColumn get passage => text()();

  TextColumn get committedOn => text().nullable()();

  TextColumn get recalledOn => text().nullable()();

  TextColumn get dueOn => text().nullable()();

  IntColumn get level => integer().nullable()();

  TextColumn get deckId => text().customConstraint('REFERENCES decks(id)')();

  @override
  Set<Column> get primaryKey => {id};
}