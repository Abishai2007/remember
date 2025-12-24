import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class AccountsRepositoryRpl extends EntitiesRepositoryRpl<AccountEntity>
    implements AccountsRepository {
  AccountsRepositoryRpl({required void Function() onUpdate})
      : super(I<EntitiesRepositoryHive<AccountEntity>>(),
            I<EntitiesRepositoryHttp<AccountEntity>>(),
            onUpdate: onUpdate);

  @override
  Future<AccountEntity> create(AccountEntity entity) async {
    entity = await httpRepo.create(entity);
    return hiveRepo.create(entity);
  }

  @override
  Future<AccountEntity> update(AccountEntity entity) async {
    final prev = await hiveRepo.read(entity.id);
    // Invariant: entity should exist when updating. Defensive fallback below.
    assert(prev != null, 'update() called for non-existent entity ${entity.id}');
    if (prev == null || prev.name != entity.name) {
      // Name change or new: HTTP first (validate uniqueness), then Hive.
      // Uses single-entity endpoint; bulk endpoint returns List error format
      // which AuthService.parseMessages doesn't handle.
      entity = stamp(entity);
      entity = await httpRepo.update(entity);
      return hiveRepo.update(entity);
    }
    // No name change: base class (Hive first + queued HTTP)
    return (await super.updateList([entity])).first;
  }

  @override
  Future<List<AccountEntity>> createList(List<AccountEntity> entities) async {
    entities = await httpRepo.createList(entities);
    return hiveRepo.createList(entities);
  }

  // Note: updateList() uses base class (offline-first). Name changes go through
  // update() which validates uniqueness via single-entity HTTP endpoint.
}
