import 'package:moor/moor.dart';
import 'package:remem_me/database/model/entities.dart';

class Decks extends Entities {

  TextColumn get title => text()();

  TextColumn get languageRef => text()();

  TextColumn get languagePsg => text()();

  TextColumn get tag => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get website => text().nullable()();

  BoolColumn get published => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}