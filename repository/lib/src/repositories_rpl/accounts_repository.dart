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

  @override
  Future<List<AccountEntity>> updateList(List<AccountEntity> entities,
      {bool isAlreadyStamped = false}) async {
    // WARNING: If bulk updates with name changes are needed in the future,
    // AuthService.parseMessages must be updated to handle List error format
    // from the bulk endpoint (currently only handles Map format).

    // Check if any entity has a name change or is new (not in Hive)
    for (final entity in entities) {
      final prev = await hiveRepo.read(entity.id);
      if (prev == null || prev.name != entity.name) {
        // Name change or new entity: HTTP first (validate uniqueness), then Hive
        entities = stampAll(entities);
        await httpRepo.updateList(entities, isAlreadyStamped: true);
        entities = await hiveRepo.updateList(entities);
        return entities;
      }
    }

    // No name changes: use base class (Hive first + queued HTTP)
    return super.updateList(entities);
  }
}
