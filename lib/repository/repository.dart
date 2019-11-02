import 'package:remem_me/dao/dao.dart';
import 'package:remem_me/model/entity.dart';


/// Proxy bridge between different data sources
abstract class Repository<T extends Entity> {

  Dao<T> dao;

  Future<List<T>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<int> insert(T item) => dao.create(item);

  Future<T> read(int id) => dao.read(id);

  Future<int> update(T item, { int timestamp }) => dao.update(item, timestamp: timestamp);

  // todo: replace delete() with markDeleted() and remove() according to
  // https://gitlab.com/remem-me/app/wikis/Internal-code-documentation-for-developers
  Future<int> delete(int id) => dao.delete(id);

  Future<int> deleteAll() => dao.deleteAll();


}