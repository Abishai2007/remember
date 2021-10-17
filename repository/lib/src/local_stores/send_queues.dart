import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';

import '../../repository.dart';

class SendQueues {
  static final SendQueues _instance = SendQueues._internal();

  final String boxName = 'send_queue';
  late final Box<List<int>> _box;

  factory SendQueues() {
    return _instance;
  }

  SendQueues._internal() {
    _loadBox();
  }

  String listKey(Type entityType, int? accountId) {
    switch (entityType) {
      case VerseEntity:
        return 'verses-$accountId';
      case TagEntity:
        return 'tags-$accountId';
      case DeckEntity:
        return 'decks-$accountId';
      case ScoreEntity:
        return 'scores-$accountId';
      case AccountEntity:
      default:
        return 'accounts';
    }
  }

  Future<void> _loadBox() async {
    await RepositoryHiveService()
        .isInitialized
        .firstWhere((bool isInitialized) => isInitialized);
    print('Getting box $boxName');
    _box = await Hive.openBox('$boxName');
  }

  /// Returns the value associated with the given [key]. If the key does not
  /// exist, `null` is returned.
  ///
  /// If [defaultValue] is specified, it is returned in case the key does not
  /// exist.
  List<int> get(Type entityType, { int? accountId }) {
    print('SendQueue from box $boxName: ${_box.values.length}');
    return _box.get(listKey(entityType, accountId), defaultValue: const <int>[])!;
  }

  /// Saves the [key] - [value] pair.
  Future<void> save(Type entityType, List<int> value, { int? accountId }) async {
    await _box.put(listKey(entityType, accountId), value);
  }

  /// Adds an id to the queue.
  Future<void> add(Type entityType, int value, { int? accountId }) async {
    final ids = [...get(entityType, accountId: accountId), value];
    await _box.put(listKey(entityType, accountId), ids);
  }

  /// Deletes the [key] - [value] pair.
  Future delete(Type entityType, { int? accountId }) async {
    await _box.delete(listKey(entityType, accountId));
  }
}
