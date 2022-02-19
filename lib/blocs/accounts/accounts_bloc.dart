import 'dart:async';

import 'package:collection/collection.dart' show IterableExtension;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/services/book_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountsRepository> {
  late final StreamSubscription connectionSubscription;
  late final StreamSubscription authBlocSubscription;
  late final StreamSubscription replicationSubscription;
  late final StreamSubscription currentAccountSubscription;
  final AuthBloc authBloc;
  final ReplicationBloc rplBloc;
  final ConnectivityCubit connectivityBloc;

  AccountsBloc(
      {required this.authBloc,
      required this.rplBloc,
      required this.connectivityBloc,
      required accountsRepository})
      : super(
            repository: accountsRepository,
            initialState: InitialEntitiesState<AccountEntity>()) {
    connectionSubscription = connectivityBloc.stream.distinct((prev, next) {
      return ![prev, next].contains(ConnectivityResult.none) || prev == next;
    }).listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none && authBloc.state is LoginSuccess) {
        if (state is AccountsLoadSuccess) {
          if (!kIsWeb) rplBloc.add(RplStarted());
        } else {
          add(EntitiesLoaded<AccountEntity>());
        }
      }
    });
    authBlocSubscription = authBloc.stream.listen((state) {
      if (state is LoginSuccess) {
        add(EntitiesLoaded<AccountEntity>());
      } else if (state is NoAuth) {
        add(NoAccountSelected());
      }
    });
    replicationSubscription = this // todo: not working on login
        .stream
        .where((state) =>
            !kIsWeb && state is AccountsLoadSuccess && state.current != null)
        .distinct((prev, next) =>
            (prev as AccountsLoadSuccess).current!.id !=
            (next as AccountsLoadSuccess).current!.id)
        .listen((state) {
      rplBloc.add(RplStarted(all: false));
    });
    currentAccountSubscription = this.stream.listen((state) {
      if (state is AccountsLoadSuccess && state.current != null) {
        AccountService().account = state.current!;
      } else {
        AccountService().account = null;
      }
    });
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEventToState(
      EntitiesEvent<AccountEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is AccountSelected) {
      yield* mapAccountSelectedToState(event);
    } else if (event is NoAccountSelected) {
      yield* mapNoAccountSelectedToState();
    }
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<AccountEntity> event) async* {
    yield EntitiesLoadInProgress();
    try {
      var entities = await repository.readList();
      if (entities.length > 0) {
        final currentId = Settings().getInt(Settings.CURRENT_ACCOUNT);
        AccountEntity? currentAccount;
        if (currentId != null) {
          currentAccount = entities.firstWhereOrNull((a) => a.id == currentId);
        }
        if (currentAccount == null) {
          currentAccount = entities[0];
          Settings().putInt(Settings.CURRENT_ACCOUNT, currentAccount.id);
        }
        final account = await _withBooks(
            Account.fromEntity(currentAccount)); // todo: transformation
        yield AccountsLoadSuccess(account, entities);
      } else {
        yield AccountsLoadSuccess(null, <AccountEntity>[]);
      }
    } on MessageException catch (e) {
      MessageService().warn(e.messages['messages']!.join('\n'));
      yield EntitiesLoadFailure<AccountEntity>('RemoteException');
    }
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEntitiesAddedToState(
      EntitiesAdded<AccountEntity> event) {
    // todo: update accounts list
    return super
        .mapEntitiesAddedToState(event)
        .asyncMap(_setCurrentAccount(event.entities));
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesUpdatedToState(
      EntitiesUpdated<AccountEntity> event) {
    return super
        .mapEntitiesUpdatedToState(event)
        .asyncMap(_setCurrentAccount(event.entities));
  }

  _setCurrentAccount(List<AccountEntity> accounts) =>
      (EntitiesState<AccountEntity> nextState) async {
        if (nextState is EntitiesLoadSuccess<AccountEntity>) {
          AccountEntity? account;
          if (accounts.length == 1 && !accounts[0].deleted) {
            account = accounts[0];
          } else if (nextState.entities.length > 0) {
            account = nextState.entities[0];
          }
          if (account != null) {
            return AccountsLoadSuccess(
                await _withBooks(Account.fromEntity(account)),
                nextState.entities);
          } else {
            return AccountsLoadSuccess(null, []);
          }
        }
        return nextState;
      };

  Stream<EntitiesState<AccountEntity>> mapAccountSelectedToState(
      AccountSelected event) async* {
    if (state is AccountsLoadSuccess) {
      Settings().putInt(Settings.CURRENT_ACCOUNT, event.account.id);
      final account = await _withBooks(
          Account.fromEntity(event.account)); // todo: transformation
      yield AccountsLoadSuccess(
          account, (state as EntitiesLoadSuccess<AccountEntity>).entities);
    }
  }

  Stream<EntitiesState<AccountEntity>> mapNoAccountSelectedToState() async* {
    yield EntitiesLoadFailure<AccountEntity>('No account selected');
  }

  Future<Account> _withBooks(Account account) async {
    final books = await BookService()
        .loadBooks(account.referenceLanguage(), account.canon);
    return account.copyWith(books: books);
  }

  @override
  Future<void> close() async {
    connectionSubscription.cancel();
    authBlocSubscription.cancel();
    replicationSubscription.cancel();
    currentAccountSubscription.cancel();
    return super.close();
  }

  @override
  List<AccountEntity> sort(List<AccountEntity> entities) {
    return entities.sortedBy((entity) => entity.name);
  }
}
