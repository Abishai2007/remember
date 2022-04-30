import 'dart:async';

import 'package:collection/collection.dart' show IterableExtension;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity> {
  late final ReplicationBloc rplBloc;
  late final CurrentAccount currentAccount;
  late final StreamSubscription connectionSubscription;
  late final StreamSubscription authBlocSubscription;
  late final StreamSubscription accountSelectedSubscription;
  late final StreamSubscription accountEditedSubscription;

  AccountsBloc()
      : super(
            repository: inject.get<EntitiesRepository<AccountEntity>>(),
            initialState: InitialEntitiesState<AccountEntity>()) {
    rplBloc = inject.get<ReplicationBloc>();
    currentAccount = inject.get<CurrentAccount>();
    final authBloc = inject.get<AuthBloc>();
    connectionSubscription =
        inject.get<ConnectivityCubit>().stream.distinct((prev, next) {
      print('prev: $prev | next: $next');
      return ![prev, next].contains(ConnectivityResult.none) || prev == next;
    }).listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none && authBloc.state is LoginSuccess) {
        if (currentAccount.state != null) {
          if (!kIsWeb) {
            print('RplStarted from ConnectivityChange');
            rplBloc.add(RplStarted());
          }
        } else if (state is! EntitiesLoadInProgress<AccountEntity>) {
          add(EntitiesLoaded<AccountEntity>());
        }
      }
    });
    authBlocSubscription = authBloc.stream.listen((authState) {
      if (authState is LoginSuccess) {
        if (state is! EntitiesLoadInProgress<AccountEntity>) {
          add(EntitiesLoaded<AccountEntity>());
        }
      } else if (authState is NoAuth) {
        currentAccount.account = null;
      }
    });
    accountSelectedSubscription = currentAccount.stream
        .distinct((prev, next) => prev?.id == next?.id)
        .listen((state) {
      TtsHandler().stop();
    });
    accountEditedSubscription = currentAccount.stream
        .distinct((prev, next) {
          return next == null || prev?.id != next.id || prev == next;
        })
        .skip(1)  // first event is not caught by distinct
        .listen((state) {
          add(EntitiesUpdated([state!]));
        });
  }

  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<AccountEntity> event) async* {
    yield EntitiesLoadInProgress();
    try {
      var entities = await repository.readList();
      if (entities.length > 0) {
        AccountEntity? currentEntity;
        final currentId = currentAccount.id;
        if (currentId != null) {
          currentEntity = entities.firstWhereOrNull((a) => a.id == currentId);
        }
        if (currentEntity == null) {
          currentEntity = entities[0];
        }
        currentAccount.account = await currentAccount.fromEntity(currentEntity);
        yield EntitiesLoadSuccess<AccountEntity>(entities);
      } else {
        yield EntitiesLoadSuccess<AccountEntity>([]);
      }
    } on MessageException catch (e) {
      MessageService().warn(e.messages['messages']!.join('\n'));
      yield EntitiesLoadFailure<AccountEntity>('RemoteException');
    }
    if (!kIsWeb) {
      print('RplStarted from EntitiesLoaded');
      rplBloc.add(RplStarted(all: false));
    }
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEntitiesAddedToState(
      EntitiesAdded<AccountEntity> event) {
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

  // todo: test to make sure a current account gets set
  _determineCurrentAccount(List<AccountEntity> options) =>
      (EntitiesState<AccountEntity> nextState) async {
        if (nextState is EntitiesLoadSuccess<AccountEntity>) {
          AccountEntity? currentEntity;
          final active = options.where((entity) => !entity.deleted).toList();
          if (active.length > 0) {
            currentEntity = active[0];
          }
          if (currentEntity != null) {
            currentAccount.account =
                await currentAccount.fromEntity(currentEntity);
          } else {
            currentAccount.account = null;
          }
        }
        return nextState;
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
