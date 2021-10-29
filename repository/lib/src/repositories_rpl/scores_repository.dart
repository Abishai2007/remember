import 'package:repository/repository.dart';

class ScoresRepositoryRpl extends EntitiesRepositoryRpl<ScoreEntity>
    implements ScoresRepository {
  ScoresRepositoryRpl(
      ScoresRepositoryHive hiveRepo, ScoresRepositoryHttp httpRepo,
      {required void Function() onUpdate})
      : super(hiveRepo, httpRepo, onUpdate: onUpdate);
}
