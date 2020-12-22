import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:repository_http/repository_http.dart';

import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountsRepository> {
  AccountsBloc({@required this.authBloc, @required accountsRepository})
      : super(
            repository: accountsRepository,
            initialState: EntitiesLoadInProgress<AccountEntity>()) {
    authBloc.listen((state) {
      if (state is LoginSuccess) {
        add(EntitiesInitiated<AccountEntity>());
      }
    });
  }

  final AuthBloc authBloc;

  @override
  Stream<EntitiesState<AccountEntity>> mapEventToState(
      EntitiesEvent<AccountEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is AccountSelected) {
      yield* mapAccountSelectedToState(event);
    }
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<AccountEntity> event) async* {
    try {
      final accounts = await this.repository.load();
      final currentId = await Settings().loadInt(Settings.CURRENT_ACCOUNT);
      AccountEntity currentAccount;
      if (currentId != null) {
        currentAccount = accounts.firstWhere((a) => a.id == currentId, orElse: () => null);
      }
      if (currentAccount == null) {
        currentAccount = accounts[0];
        Settings().saveInt(Settings.CURRENT_ACCOUNT, currentAccount.id);
      }
      yield AccountsLoadSuccess(currentAccount, accounts);
    } catch (e) {
      yield EntitiesLoadFailure<AccountEntity>(e.toString());
    }
  }

  Stream<EntitiesState<AccountEntity>> mapAccountSelectedToState(
      AccountSelected event) async* {
    if (state is EntitiesLoadSuccess<AccountEntity>) {
      Settings().saveInt(Settings.CURRENT_ACCOUNT, event.account.id);
      yield AccountsLoadSuccess(event.account,
          (state as EntitiesLoadSuccess<AccountEntity>).entities);
    }
  }
}
