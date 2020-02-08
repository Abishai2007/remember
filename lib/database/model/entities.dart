import 'package:moor/moor.dart';

abstract class Entities extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}