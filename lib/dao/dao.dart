import 'package:flake_uuid/flake_uuid.dart';
import 'package:moor_flutter/moor_flutter.dart';


abstract class Entities extends Table {
  IntColumn get id => integer()();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  int generateId() {
    return flake64.nextInt();
  }
}


