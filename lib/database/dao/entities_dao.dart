import 'package:moor/moor.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/database/model/entities.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

abstract class EntitiesDao<T extends Entities, E extends DataClass> extends DatabaseAccessor<UserDatabase> {
  EntitiesDao(UserDatabase db, this._table) : super(db);
  final TableInfo<T, E> _table;


  /// Gets all items
  Future<List<E>> all() => select(_table).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(_table)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record as Insertable<Entity>
  Future<String> createEntry(dynamic entry) async {
    String id = entry.id.present ? entry.id.value : IdUtil.generate();
    await into(_table)
        .insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record as Entity
  Future<E> readEntry(String id) {
    return (select(_table)..where((dynamic entry) => entry.id.equals(id))).getSingle();
  }

  /// Updates  record as Insertable<Entity>
  Future<bool> updateEntry(dynamic entry) {
    final dynamic companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(_table)
        .replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record as Entity
  Future<int> deleteEntry(String id) {
    return (delete(_table)..where((dynamic entry) => entry.id.equals(id))).go();
  }
}
