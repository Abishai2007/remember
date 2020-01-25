import 'package:moor/moor.dart';

class Tags extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get name => text()();

  TextColumn get deckId => text().customConstraint('REFERENCES decks(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

class VerseTagRelations extends Table {
  TextColumn get verseId => text().customConstraint('REFERENCES verses(id)')();

  TextColumn get tagId => text().customConstraint('REFERENCES tags(id)')();

  @override
  Set<Column> get primaryKey => {verseId, tagId};

  @override
  bool get withoutRowId => true;
}