import 'package:repository/repository.dart';

class TagsRepositoryRpl extends EntitiesRepositoryRpl<TagEntity>
    implements TagsRepository {
  TagsRepositoryRpl(TagsRepositoryHive hiveRepo, TagsRepositoryHttp httpRepo,
      {required void Function() onUpdate})
      : super(hiveRepo, httpRepo, onUpdate: onUpdate);
}
