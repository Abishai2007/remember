import 'package:repository/repository.dart';

class VersesRepositoryRpl extends EntitiesRepositoryRpl<VerseEntity>
    implements VersesRepository {
  VersesRepositoryRpl(
      VersesRepositoryHive hiveRepo, VersesRepositoryHttp httpRepo,
      {required void Function() onUpdate})
      : super(hiveRepo, httpRepo, onUpdate: onUpdate);
}
