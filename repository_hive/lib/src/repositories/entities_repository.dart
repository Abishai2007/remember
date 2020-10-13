
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository_hive/src/model_adapters/entity_adapter.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesRepositoryHive<T extends Entity, A extends EntityAdapter<T>> implements EntitiesRepository<T> {
  final String boxName;
  final A adapter;

  Box<T> _box;

  EntitiesRepositoryHive(this.boxName, this.adapter);


  Future<Box<T>> getBox() async {
    await Hive.initFlutter();
    Hive.registerAdapter(this.adapter);
    return Hive.openBox(this.boxName);
  }

  @override
  Future<List<T>> load() async {
    if (_box == null) _box = await getBox();
    print('Tags from box ${_box.values.length}');
    return _box.values.isNotEmpty ?_box.values.toList() : sample();
  }


  @override
  Future save(List<T> entities) async {
    if (_box == null) _box = await getBox();
    final entries = Map<String, T>.fromIterable(entities, key: (v) => v.id.toString(), value: (v) => v);
    await _box.putAll(entries);
  }


  List<T> sample() {
    return [];
  }

}