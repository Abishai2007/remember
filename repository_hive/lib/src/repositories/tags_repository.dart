
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository_hive/src/model_adapters/tag_adapter.dart';
import 'package:repository_core/repository_core.dart';

class TagsRepositoryHive implements TagsRepository {
  static final TagsRepositoryHive _instance = TagsRepositoryHive._internal();

  factory TagsRepositoryHive() {
    return _instance;
  }

  TagsRepositoryHive._internal();

  Box<Tag> _box;

  Future<Box<Tag>> getBox() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TagAdapter());
    return Hive.openBox('tags');
  }

  @override
  Future<List<Tag>> loadTags() async {
    if (_box == null) _box = await getBox();
    return _box.values.isNotEmpty ?_box.values.toList() : sample();
  }


  @override
  Future saveTags(List<Tag> tags) async {
    if (_box == null) _box = await getBox();
    final entries = Map<String, Tag>.fromIterable(tags, key: (v) => v.id.toString(), value: (v) => v);
    await _box.putAll(entries);
  }


  List<Tag> sample() {
    return [
      Tag(
        'Bible Study',
        id: 1,
      ),
      Tag(
        'God\'s Unfailing Love',
        id: 2,
      ),
      Tag(
        'Human Failure',
        id: 3,
      ),
    ];

  }

}