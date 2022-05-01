import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class AccountsRepositoryRpl extends EntitiesRepositoryRpl<AccountEntity>
    implements AccountsRepository {
  AccountsRepositoryRpl({required void Function() onUpdate})
      : super(inject.get<EntitiesRepositoryHive<AccountEntity>>(),
            inject.get<EntitiesRepositoryHttp<AccountEntity>>(),
            onUpdate: onUpdate);

  @override
  Future create(AccountEntity entity) async {
    return httpRepo.create(entity);
  }

  @override
  Future update(AccountEntity entity) async {
    return httpRepo.update(entity);
  }

  @override
  Future delete(AccountEntity entity) async {
    return httpRepo.delete(entity);
  }

  @override
  Future createList(List<AccountEntity> entities) async {
    return httpRepo.createList(entities);
  }

  @override
  Future updateList(List<AccountEntity> entities,
      {bool isAlreadyStamped = false}) async {
    return httpRepo.updateList(entities, isAlreadyStamped: isAlreadyStamped);
  }

  @override
  Future deleteList(List<AccountEntity> entities) async {
    return httpRepo.deleteList(entities);
  }
}
