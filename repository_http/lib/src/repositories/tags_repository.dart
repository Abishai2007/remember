
import 'package:flutter/cupertino.dart';
import 'package:repository_core/repository_core.dart';

import 'entities_repository.dart';

class TagsRepositoryHttp extends EntitiesRepositoryHttp<TagEntity> implements TagsRepository {
  static final TagsRepositoryHttp _instance = TagsRepositoryHttp._internal('tags');

  factory TagsRepositoryHttp() {
    return _instance;
  }

  TagsRepositoryHttp._internal(String boxName): super(boxName);

  @override
  TagEntity parseItem(Map<String, Object> json) {
    return TagEntity.fromJson(json);
  }

  @override
  List<TagEntity> sample() {
    return [
      TagEntity(
        'Bible Study',
        id: 1,
      ),
      TagEntity(
        'God\'s Unfailing Love',
        id: 2,
      ),
      TagEntity(
        'Human Failure',
        id: 3,
      ),
    ];

  }

}