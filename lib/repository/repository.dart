import 'package:remem_me/dao/dao.dart';
import 'package:remem_me/model/entity.dart';


/// Proxy bridge between different data sources
class Repository<T extends Entity> {
  Dao<T> dao;

  Future<List<T>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<int> insert(T item) => dao.create(item);

  Future<int> update(T item) => dao.update(item);

  Future<int> delete(int id) => dao.delete(id);

  Future<int> deleteAll() => dao.deleteAll();


}