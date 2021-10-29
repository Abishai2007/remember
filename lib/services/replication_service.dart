import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

/// Goes through all replication queues,
/// sends all items in the queues,
/// uses repository's updateList() method
class ReplicationService {
  final _replicators = <Type, Replicator>{};
  final _order = [TagEntity, VerseEntity, ScoreEntity];

  static final ReplicationService _instance = ReplicationService._internal();

  factory ReplicationService() {
    return _instance;
  }

  ReplicationService._internal();

  Future<void> register(Type entityType, Replicator replicator) async {
    _replicators.putIfAbsent(entityType, () => replicator);
    await _receiveWhenReady(
      entityType,
      await getLastReceived(entityType),
      Settings().deviceId,
    );
  }

  Future<void> replicate() async {
    await send();
    await receive();
  }

  Future<void> replicateAll() async {
    await sendAll();
    await receiveAll();
  }

  Future<void> send() async {
    final accountState =
        _replicators[AccountEntity]!.bloc.state as AccountsLoadSuccess;
    for (var entityType in _order) {
      await _replicators[entityType]!.sendQueued(accountState.entities);
    }
  }

  Future<void> sendAll() async {
    final accountState =
    _replicators[AccountEntity]!.bloc.state as AccountsLoadSuccess;
    for (var entityType in _order) {
      await _replicators[entityType]!.sendAll(accountState.entities);
    }
  }

  Future<void> receive() async {
    for (var entityType in _order) {
      await _receiveWhenReady(
          entityType, await getLastReceived(entityType), Settings().deviceId);
    }
  }

  Future<void> receiveAll() async {
    for (var entityType in _order) {
      await _receiveWhenReady(entityType, null, null);
    }
  }

  Future<void> _receiveWhenReady(
      Type entityType, int? since, int? client) async {
    try {
      await _replicators[entityType]!.receiveWhenReady(since, client,
          currentAccountId: await _currentAccountId);
      await setLastReceived(entityType);
    } on MessageException catch (e) {
      print(e.messages['messages']?.join('/n'));
    }
  }

  Future<int> getLastReceived(Type entityType) async {
    return (await Settings().loadInt(
        '${Settings.LAST_RECEIVED}_${repositoryKey(entityType)}',
        defaultValue: 0))!;
  }

  Future<void> setLastReceived(Type entityType) async {
    await Settings().saveInt(
        '${Settings.LAST_RECEIVED}_${repositoryKey(entityType)}',
        IdGenerator().now());
  }

  Future<int?> get _currentAccountId async {
    final bloc = _replicators[AccountEntity]!.bloc as AccountsBloc;
    if (bloc.state is AccountsLoadSuccess) {
      return (bloc.state as AccountsLoadSuccess).currentAccount?.id;
    } else {
      final state = await bloc.stream
          .where((state) => state is AccountsLoadSuccess)
          .first;
      return (state as AccountsLoadSuccess).currentAccount?.id;
    }
  }
}
