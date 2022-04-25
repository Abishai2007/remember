import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class TagsRepositoryRpl extends EntitiesRepositoryRpl<TagEntity>
    implements TagsRepository {
  TagsRepositoryRpl({required void Function() onUpdate})
      : super(inject.get<EntitiesRepositoryHive<TagEntity>>(),
            inject.get<EntitiesRepositoryHttp<TagEntity>>(),
            onUpdate: onUpdate);
}
