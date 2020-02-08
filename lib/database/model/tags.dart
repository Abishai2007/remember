import 'package:moor/moor.dart';
import 'package:remem_me/database/model/entities.dart';

class Tags extends Entities {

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