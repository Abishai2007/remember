import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class AccountsRepositoryRpl extends EntitiesRepositoryRpl<AccountEntity>
    implements AccountsRepository {
  AccountsRepositoryRpl({required void Function() onUpdate})
      : super(inject.get<EntitiesRepositoryHive<AccountEntity>>(),
            inject.get<EntitiesRepositoryHttp<AccountEntity>>(),
            onUpdate: onUpdate);
}
