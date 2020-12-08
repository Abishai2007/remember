import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountsRepository> {
  AccountsBloc({@required accountsRepository})
      : super(
            repository: accountsRepository,
            initialState: EntitiesLoadInProgress<AccountEntity>());

  @override
  Stream<EntitiesState<AccountEntity>> mapEventToState(
      EntitiesEvent<AccountEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is AccountSelected) {
      yield* mapAccountSelectedToState(event);
    }
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState() async* {
    try {
      final entities = await this.repository.load();
      yield AccountsLoadSuccess(entities[0], entities);
    } catch (_) {
      yield EntitiesLoadFailure<AccountEntity>();
    }
  }

  Stream<EntitiesState<AccountEntity>> mapAccountSelectedToState(
      AccountSelected event) async* {
    if (state is EntitiesLoadSuccess<AccountEntity>) {
      yield AccountsLoadSuccess(event.account,
          (state as EntitiesLoadSuccess<AccountEntity>).entities);
    }
  }
}
