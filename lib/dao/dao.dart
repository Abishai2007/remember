import 'package:moor_flutter/moor_flutter.dart';


abstract class Entities extends Table {
  IntColumn get id => integer()();
  IntColumn get timestamp => integer().withDefault(Variable(DateTime.now().millisecondsSinceEpoch))();
  BoolColumn get deleted => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

