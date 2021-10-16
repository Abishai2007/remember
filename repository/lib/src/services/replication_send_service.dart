import 'package:repository_core/repository_core.dart';

import '../../repository.dart';

/// Goes through all local repositories
/// sends all items after last timestamp
/// uses repository's updateList() method
class ReplicationSendService {
  final types = [VerseEntity, TagEntity, ScoreEntity];
  final httpRepos = <Type, EntitiesRepositoryHttp>{};
  final hiveRepos = <Type, EntitiesRepositoryHive>{};
  final sendQueues = SendQueues();


  static final ReplicationSendService _instance = ReplicationSendService
      ._internal();

  factory ReplicationSendService() {
    return _instance;
  }

  ReplicationSendService._internal();

  send() async {
    final accountIds = sendQueues.get(AccountEntity);
    await _sendEntities(accountIds, AccountEntity);
    final allAccounts = await hiveRepos[AccountEntity]!.readList(); // todo: use synchronous method
    for(var account in allAccounts) {
      for(var type in [TagEntity, VerseEntity, ScoreEntity]) {
        final ids = sendQueues.get(type, accountId: account.id);
        await _sendEntities(ids, type);
      }
    }
  }

  Future<void> _sendEntities(List<String> ids, Type type) async {
    final entities = <Entity>[];
    for(var id in ids) {
      entities.add((await hiveRepos[type]!.read(id))!);
    }
    if(entities.isNotEmpty) {
      httpRepos[type]!.updateList(entities);
    }
  }

}
