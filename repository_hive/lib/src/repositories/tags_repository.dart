
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/src/model_adapters/tag_adapter.dart';
import 'package:repository_hive/src/repositories/entities_repository.dart';

class TagsRepositoryHive extends EntitiesRepositoryHive<Tag, TagAdapter> implements TagsRepository {
  static final TagsRepositoryHive _instance = TagsRepositoryHive._internal('tags', TagAdapter());

  factory TagsRepositoryHive() {
    return _instance;
  }

  TagsRepositoryHive._internal(String boxName, TagAdapter adapter): super(boxName, adapter);

  @override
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