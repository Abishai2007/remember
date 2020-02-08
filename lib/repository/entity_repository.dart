import 'package:moor/moor.dart';
import 'package:remem_me/database/dao/entities_dao.dart';

/// Proxy bridge between different data sources
class EntityRepository<D extends EntitiesDao, E extends DataClass> {
  EntityRepository(this.dao);
  final D dao;

  Future<List<E>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<String> insert(Insertable<E> item) => dao.createEntry(item);

  Future<E> read(String id) => dao.readEntry(id);

  Future<bool> update(Insertable<E> item, { int modified }) => dao.updateEntry(item);

  Future<int> delete(String id) => dao.deleteEntry(id);
}
