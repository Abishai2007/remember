import 'dart:async';

import 'package:collection/collection.dart' show IterableExtension;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountsRepository> {
  late final Stream<EntitiesState<AccountEntity>> currentAccountStream;
  late final StreamSubscription connectionSubscription;
  late final StreamSubscription authBlocSubscription;
  late final StreamSubscription accountSelectedSubscription;
  late final StreamSubscription accountEditedSubscription;
  final AuthBloc authBloc;
  final ReplicationBloc rplBloc;
  final ConnectivityCubit connectivityBloc;
  late CurrentAccount currentAccount;

  AccountsBloc(
      {required this.authBloc,
      required this.rplBloc,
      required this.connectivityBloc,
      required accountsRepository})
      : super(
            repository: accountsRepository,
            initialState: InitialEntitiesState<AccountEntity>()) {
    currentAccount = inject<CurrentAccount>();
    connectionSubscription = connectivityBloc.stream.distinct((prev, next) {
      return ![prev, next].contains(ConnectivityResult.none) || prev == next;
    }).listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none && authBloc.state is LoginSuccess) {
        if (currentAccount.state.next != null) {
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
        currentAccount.push(null);
      }
    });
    accountSelectedSubscription = currentAccount.stream
        .where((state) => state.prev?.id != state.next?.id)
        .listen((state) {
      if (state.next != null) {
        AccountService().account = state.next;
        rplBloc.add(RplStarted(all: false));
      }
      TtsHandler().stop();
    });
    accountEditedSubscription = currentAccount.stream
        .where((state) =>
            state.next != null &&
            state.prev?.id == state.next?.id &&
            state.prev != state.next)
        .listen((state) {
      add(EntitiesUpdated([state.next!]));
    });
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<AccountEntity> event) async* {
    yield EntitiesLoadInProgress();
    try {
      var entities = await repository.readList();
      if (entities.length > 0) {
        AccountEntity? currentEntity;
        final currentId = AccountService().accountId;
        if (currentId != null) {
          currentEntity = entities.firstWhereOrNull((a) => a.id == currentId);
        }
        if (currentEntity == null) {
          currentEntity = entities[0];
        }
        currentAccount.push(await AccountService().fromEntity(currentEntity));
        yield EntitiesLoadSuccess<AccountEntity>(entities);
      } else {
        yield EntitiesLoadSuccess<AccountEntity>([]);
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
    _updateCurrentAccount(event.entities);
    return super.mapEntitiesAddedToState(event);
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesUpdatedToState(
      EntitiesUpdated<AccountEntity> event) {
    _updateCurrentAccount(event.entities);
    return super.mapEntitiesUpdatedToState(event);
  }

  void _updateCurrentAccount(List<AccountEntity> options) =>
      (EntitiesState<AccountEntity> nextState) async {
        if (nextState is EntitiesLoadSuccess<AccountEntity>) {
          AccountEntity? currentEntity;
          final active = options.where((entity) => !entity.deleted).toList();
          if (active.length > 0) {
            currentEntity = active[0];
          }
          if (currentEntity != null) {
            currentAccount
                .push(await AccountService().fromEntity(currentEntity));
          } else {
            currentAccount.push(null);
          }
        }
      };

  @override
  Future<void> close() async {
    connectionSubscription.cancel();
    authBlocSubscription.cancel();
    accountSelectedSubscription.cancel();
    accountEditedSubscription.cancel();
    return super.close();
  }

  @override
  List<AccountEntity> sort(List<AccountEntity> entities) {
    return entities.sortedBy((entity) => entity.name);
  }
}
