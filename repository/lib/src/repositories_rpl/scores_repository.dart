import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class ScoresRepositoryRpl extends EntitiesRepositoryRpl<ScoreEntity>
    implements ScoresRepository {
  ScoresRepositoryRpl({required void Function() onUpdate})
      : super(inject.get<EntitiesRepositoryHive<ScoreEntity>>(),
            inject.get<EntitiesRepositoryHttp<ScoreEntity>>(),
            onUpdate: onUpdate);
}
