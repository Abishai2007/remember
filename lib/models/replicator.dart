import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

import '../blocs/current_account/current_account.dart';
import '../utils/bloc.dart';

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

  /// Receives items since timestamp if entities are loaded locally (EntitiesLoadSuccess)
  /// Receives all items if loading local entities has failed (EntitiesLoadFailure)
  /// Receives items from all accounts, but ui blocs are updated with visible ones only
  /// (depending on current account)
  Future<void> receiveWhenReady(int? since, int? client) async {
    var state = await BlocUtil.firstOf<EntitiesEvent<T>, EntitiesState<T>>(
        bloc, [EntitiesLoadSuccess<T>, EntitiesLoadFailure<T>]);
    return _receive(state is EntitiesLoadSuccess<T> ? since : null, client,
        state: state);
  }

  Future<void> _receive(int? since, int? client,
      {EntitiesState<T>? state}) async {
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
        if (since == null || _isVisible(remoteItem) && !remoteItem.deleted) {
          added.add(remoteItem);
        }
      } else if (localItem.modified < remoteItem.modified) {
        if (remoteItem.deleted) {
          rpl.hiveRepo.delete(localItem);
        } else {
          rpl.hiveRepo.update(remoteItem);
        }
        if (since != null && _isVisible(remoteItem)) {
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

  bool _isVisible(T item) {
    return item is! Accountable || item.accountId == CurrentAccount().accountId;
  }
}
