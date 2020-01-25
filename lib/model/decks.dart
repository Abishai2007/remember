import 'package:moor/moor.dart';

class Decks extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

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