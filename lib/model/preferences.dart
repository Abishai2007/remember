import 'package:moor/moor.dart';

class Preferences extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get key => text()();

  TextColumn get type => text()();

  TextColumn get value => text()();

  TextColumn get parentId => text()
      .nullable()
      .customConstraint('NULL REFERENCES preferences(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

