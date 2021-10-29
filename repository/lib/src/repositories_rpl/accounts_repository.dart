import 'package:repository/repository.dart';

class AccountsRepositoryRpl extends EntitiesRepositoryRpl<AccountEntity>
    implements AccountsRepository {

  AccountsRepositoryRpl(
      AccountsRepositoryHive hiveRepo, AccountsRepositoryHttp httpRepo,
      {required void Function() onUpdate})
      : super(hiveRepo, httpRepo, onUpdate: onUpdate);
}
