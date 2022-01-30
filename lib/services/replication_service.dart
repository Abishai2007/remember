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
    print('ReplicationService.register(entityType=$entityType)');
    await Settings().init();
    _replicators.putIfAbsent(entityType, () => replicator);
    if (_order.contains(entityType)) {
      await _receiveWhenReady(
        entityType,
        _getLastReceived(entityType),
        Settings().deviceId,
      );
    }
  }

  Future<void> replicate({bool all = false}) async {
    await send(all: all);
    await receive(all: all);
  }

  Future<void> send({bool all = false}) async {
    await Settings().init();
    final accountState = _replicators[AccountEntity]!.bloc.state;
    if (!(accountState is AccountsLoadSuccess)) {
      throw MessageException({
        'messages': [L10n.current.t8('Account.none')]
      });
    }
    final errors = <String, List<String>>{};
    for (var entityType in _order) {
      final replicator = _replicators[entityType]!;  // todo: can be null
      try {
        all
            ? await replicator.sendAll(accountState.entities)
            : await replicator.sendQueued(accountState.entities);
      } on MessageException catch (e) {
        errors.addAll(e.messages);
      }
    }
    if (errors.isNotEmpty) {
      throw MessageException(errors);
    }
  }

  Future<void> receive({bool all = false}) async {
    print('ReplicationService.receive(all=$all)');
    await Settings().init();
    final errors = <String, List<String>>{};
    for (var entityType in _order) {
      final since = all ? null : _getLastReceived(entityType);
      final client = all ? null : Settings().deviceId;
      try {
        await _receiveWhenReady(entityType, since, client);
      } on MessageException catch (e) {
        errors.addAll(e.messages);
      }
    }
    if (errors.isNotEmpty) {
      throw MessageException(errors);
    }
  }

  Future<void> clearLocalStorage() async {
    await Settings().init();
    final accountState =
        _replicators[AccountEntity]!.bloc.state as AccountsLoadSuccess;
    for (var entityType in _order) {
      await _replicators[entityType]!.clearLocalStorage(accountState.entities);
      _deleteLastReceived(entityType);
    }
    Settings().delete(Settings.RPL_DEVICE_ID);
  }

  Future<void> _receiveWhenReady(
      Type entityType, int? since, int? client) async {
    await _replicators[entityType]!.receiveWhenReady(since, client,
        currentAccountId: await _currentAccountId);
    _setLastReceived(entityType);
  }

  int _getLastReceived(Type entityType) {
    final key = '${Settings.RPL_LAST_RECEIVED}_${repositoryKey(entityType)}';
    final value = Settings().getInt('${Settings.RPL_LAST_RECEIVED}_${repositoryKey(entityType)}') ?? 0;
    print('ReplicationService.getLastReceived $key $value');
    return value;
  }

  void _setLastReceived(Type entityType) async {
    final key = '${Settings.RPL_LAST_RECEIVED}_${repositoryKey(entityType)}';
    final value = IdGenerator().now();
    Settings().putInt(key, IdGenerator().now());
    print('ReplicationService.setLastReceived $key $value');
  }

  void _deleteLastReceived(Type entityType) async {
    Settings().delete('${Settings.RPL_LAST_RECEIVED}_${repositoryKey(entityType)}');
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
