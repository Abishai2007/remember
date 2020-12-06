import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountsRepository> {
  AccountsBloc({@required accountsRepository})
      : super(
            repository: accountsRepository,
            initialState: EntitiesLoadInProgress<AccountEntity>());
}
