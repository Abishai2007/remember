
import 'package:repository_core/repository_core.dart';

import 'entities_repository.dart';

class AccountsRepositoryHttp extends EntitiesRepositoryHttp<AccountEntity> implements AccountsRepository {
  static final AccountsRepositoryHttp _instance = AccountsRepositoryHttp._internal('accounts/');

  factory AccountsRepositoryHttp() {
    return _instance;
  }

  AccountsRepositoryHttp._internal(String path): super(path);

  @override
  AccountEntity parseItem(Map<String, Object> json) {
    return AccountEntity.fromJson(json);
  }

  @override
  List<AccountEntity> sample() {
    return [
      AccountEntity(
        'Test',
        id: 1,
      ),
      AccountEntity(
        'Demo',
        id: 2,
      ),
      AccountEntity(
        'My Verses',
        id: 3,
      ),
    ];

  }

}