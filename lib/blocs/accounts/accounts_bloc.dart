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
    currentAccountStream = this
        .stream
        .where((state) =>
            state is EntitiesLoadFailure<AccountEntity> ||
            state is AccountsLoadSuccess &&
                (state.previous is! AccountsLoadSuccess ||
                    (state.previous as AccountsLoadSuccess).current?.id !=
                        state.current?.id))
        .asBroadcastStream();

    currentAccountSubscription = currentAccountStream
        .listen((state) {
      if (state is AccountsLoadSuccess && state.current != null) {
        AccountService().account = state.current;
        rplBloc.add(RplStarted(all: false));
      }
      TtsHandler().stop();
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
        AccountEntity? currentEntity;
        final currentId = AccountService().accountId;
        if (currentId != null) {
          currentEntity = entities.firstWhereOrNull((a) => a.id == currentId);
        }
        if (currentEntity == null) {
          currentEntity = entities[0];
        }
        final currentAccount = await AccountService().fromEntity(currentEntity);
        yield AccountsLoadSuccess(entities,
            current: currentAccount, previous: state);
      } else {
        yield AccountsLoadSuccess(<AccountEntity>[],
            current: null, previous: state);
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
        .asyncMap(_determineCurrentAccount(event.entities));
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesUpdatedToState(
      EntitiesUpdated<AccountEntity> event) {
    return super
        .mapEntitiesUpdatedToState(event)
        .asyncMap(_determineCurrentAccount(event.entities));
  }

  _determineCurrentAccount(List<AccountEntity> options) =>
      (EntitiesState<AccountEntity> nextState) async {
        if (nextState is EntitiesLoadSuccess<AccountEntity>) {
          AccountEntity? currentEntity;
          final active = options.where((entity) => !entity.deleted).toList();
          if (active.length > 0) {
            currentEntity = active[0];
          }
          if (currentEntity != null) {
            return AccountsLoadSuccess(nextState.entities,
                current: await AccountService().fromEntity(currentEntity),
                previous: state);
          } else {
            return AccountsLoadSuccess(nextState.entities,
                current: null, previous: state);
          }
        }
        return nextState;
      };

  Stream<EntitiesState<AccountEntity>> mapAccountSelectedToState(
      AccountSelected event) async* {
    if (state is AccountsLoadSuccess) {
      yield AccountsLoadSuccess(
          (state as EntitiesLoadSuccess<AccountEntity>).entities,
          current: await AccountService().fromEntity(event.account),
          previous: state);
    }
  }

  Stream<EntitiesState<AccountEntity>> mapNoAccountSelectedToState() async* {
    yield EntitiesLoadFailure<AccountEntity>('No account selected');
  }

  @override
  Future<void> close() async {
    connectionSubscription.cancel();
    authBlocSubscription.cancel();
    currentAccountSubscription.cancel();
    return super.close();
  }

  @override
  List<AccountEntity> sort(List<AccountEntity> entities) {
    return entities.sortedBy((entity) => entity.name);
  }
}
