import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class TagsRepositoryRpl extends EntitiesRepositoryRpl<TagEntity>
    implements TagsRepository {
  TagsRepositoryRpl({required void Function() onUpdate})
      : super(di<EntitiesRepositoryHive<TagEntity>>(),
            di<EntitiesRepositoryHttp<TagEntity>>(),
            onUpdate: onUpdate);
}
