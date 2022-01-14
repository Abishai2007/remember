import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class Replicator<T extends Entity> {
  final Type entityType;
  final EntitiesBloc<T, EntitiesRepository<T>> bloc;

  Replicator(this.entityType, this.bloc);

  Future<void> sendQueued(List<AccountEntity> accounts) async {
    final rpl = bloc.repository as EntitiesRepositoryRpl<T>;
    final entities = <T>[];
    if (entityType == AccountEntity) {
      final queue = Queues().get(entityType);
      for (var id in queue) {
        entities.add((await rpl.hiveRepo.read(id))!);
      }
    } else {
      for (var account in accounts) {
        final queue = Queues().get(entityType, accountId: account.id);
        for (var id in queue) {
          entities.add((await rpl.hiveRepo.read(id, accountId: account.id))!);
        }
      }
    }
    await _sendAndClear(entities, accounts);
  }

  Future<void> sendAll(List<AccountEntity> accounts) async {
    final rpl = bloc.repository as EntitiesRepositoryRpl<T>;
    final entities = <T>[];
    if (entityType == AccountEntity) {
      entities.addAll(await rpl.hiveRepo.readList());
    } else {
      for (var account in accounts) {
        entities.addAll(await rpl.hiveRepo.readList(accountId: account.id));
      }
    }
    await _sendAndClear(entities, accounts);
  }

  Future<void> _sendAndClear(
      List<T> entities, List<AccountEntity> accounts) async {
    final rpl = bloc.repository as EntitiesRepositoryRpl<T>;
    if (entities.isNotEmpty) {
      await rpl.httpRepo.updateList(entities, isAlreadyStamped: true);
      for (var account in accounts) {
        await Queues().delete(entityType, accountId: account.id);
      }
      for (var entity in entities) {
        if (entity.deleted) await rpl.hiveRepo.delete(entity);
      }
    }
  }

  Future<void> clearLocalStorage(List<AccountEntity> accounts) async {
    final rpl = bloc.repository as EntitiesRepositoryRpl<T>;
    for (var account in accounts) {
      rpl.hiveRepo.clear(account.id);
    }
  }

  Future<void> receiveWhenReady(int? since, int? client,
      {int? currentAccountId}) async {
    var state = bloc.state;
    if ((entityType == AccountEntity || currentAccountId != null) &&
        state is! EntitiesLoadSuccess<T> &&
        state is! EntitiesLoadFailure<T>) {
      state = await bloc.stream
          .where((state) =>
              state is EntitiesLoadSuccess<T> ||
              state is EntitiesLoadFailure<T>)
          .first;
    }
    if (state is EntitiesLoadSuccess<T>) {
      return _receive(since, client, currentAccountId: currentAccountId);
    } else {
      throw MessageException({
        'messages': ['Replicator: No entities of type $entityType loaded.']
      });
    }
  }

  Future<void> _receive(int? since, int? client,
      {int? currentAccountId}) async {
    final rpl = bloc.repository as EntitiesRepositoryRpl<T>;
    final received = await rpl.httpRepo
        .readList(deleted: null, since: since, client: client);
    final added = <T>[];
    final updated = <T>[];
    for (var remoteItem in received) {
      final localItem = await rpl.hiveRepo.read(remoteItem.id,
          accountId: remoteItem is Accountable ? remoteItem.accountId : null);
      if (localItem == null) {
        rpl.hiveRepo.create(remoteItem);
        if ((!(remoteItem is Accountable) ||
                remoteItem.accountId == currentAccountId) &&
            !remoteItem.deleted) {
          added.add(remoteItem);
        }
      } else if (localItem.modified < remoteItem.modified) {
        if (remoteItem.deleted) {
          rpl.hiveRepo.delete(localItem);
        } else {
          rpl.hiveRepo.update(remoteItem);
        }
        if (!(remoteItem is Accountable) ||
            remoteItem.accountId == currentAccountId) {
          updated.add(remoteItem);
        }
      }
    }
    if (updated.isNotEmpty) {
      bloc.add(EntitiesUpdated<T>(updated, persist: false));
    }
    if (added.isNotEmpty) {
      bloc.add(EntitiesAdded<T>(added, persist: false));
    }
  }
}
