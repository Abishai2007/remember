import 'package:moor/moor.dart';
import 'package:remem_me/database/model/entities.dart';

class Preferences extends Entities {

  TextColumn get key => text()();

  TextColumn get type => text()();

  TextColumn get value => text()();

  TextColumn get deckId => text()
      .nullable()
      .customConstraint('REFERENCES decks(id)')();

  TextColumn get parentId => text()
      .nullable()
      .customConstraint('NULL REFERENCES preferences(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

