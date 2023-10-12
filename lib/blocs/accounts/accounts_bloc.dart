import 'dart:async';
import 'dart:collection';

import 'package:collection/collection.dart' show IterableExtension;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:repository/repository.dart';

import '../../models/models.dart';
import '../blocs.dart';

class AccountsBloc extends EntitiesBloc<AccountEntity, AccountEntity> {
  static final _log = Logger('AccountsBloc');
  late final ReplicationBloc? rplBloc;
  late final AuthBloc auth;
  late final CurrentAccount currentAccount;
  late final StreamSubscription? connectionSubscription;
  late final StreamSubscription accountSelectedSubscription;

  AccountsBloc(
      [EntitiesState<AccountEntity>? initialState =
          const InitialEntitiesState<AccountEntity>()])
      : super(
            repository: di.get<EntitiesRepository<AccountEntity>>(),
            initialState: initialState) {
    if (!kIsWeb && di.isRegistered<ReplicationBloc>()) {
      rplBloc = di.get<ReplicationBloc>();
    }
    auth = di.get<AuthBloc>();
    currentAccount = di.get<CurrentAccount>();
    if(di.isRegistered<ConnectivityCubit>()) {
      connectionSubscription =
          di
              .get<ConnectivityCubit>()
              .stream
              .distinct((prev, next) {
            _log.fine('prev: $prev | next: $next');
            return ![prev, next].contains(ConnectivityResult.none) ||
                prev == next;
          }).listen((ConnectivityResult result) {
            if (result != ConnectivityResult.none &&
                auth.state is LoginSuccess) {
              if (currentAccount.state != null) {
                if (rplBloc != null) {
                  _log.fine('RplStarted from ConnectivityChange');
                  rplBloc!.add(const RplStarted());
                }
              } else if (state is! EntitiesLoadInProgress<AccountEntity>) {
                add(EntitiesLoaded<AccountEntity>());
              }
            }
          });
    }
    accountSelectedSubscription =
        currentAccount.selected().listen((state) async {
      TtsHandler().stop();
      di.get<UndoBloc>().add(UndoCleared());
      if (rplBloc != null && state != null && rplBloc!.state is! ReplicationInProgress) {
        _log.fine('RplStarted from Account selected');
        rplBloc!.add(const RplStarted());
      }
      final dueBloc = di.get<OrderedVersesDueBloc>();
      var orderState = await dueBloc.stream.firstWhere(dueBloc.completed);
      if (orderState is OrderSuccess) {
        di
            .get<TabBloc>()
            .add(TabUpdated(orderState.verses.isEmpty ? VerseBox.NEW : VerseBox.DUE));
      }
    });
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEntitiesLoadedToState(
      EntitiesLoaded<AccountEntity> event) async* {
    yield EntitiesLoadInProgress();
    try {
      var entities = toSorted(await repository.readList());
      if (entities.isNotEmpty) {
        AccountEntity? currentEntity;
        final currentId = currentAccount.id;
        if (currentId > -1) {
          currentEntity = entities.firstWhereOrNull((a) => a.id == currentId);
        }
        currentEntity ??= entities.first;
        await currentAccount.setEntity(currentEntity);
      }
      yield EntitiesLoadSuccess<AccountEntity>(entities);
    } on MessageException catch (e) {
      MessageService().warn(e.messages['messages']!.join('\n'));
      yield EntitiesLoadFailure<AccountEntity>('AccountsLoadedException');
    } on Exception catch (e) {
      MessageService().warn(e.toString());
      yield EntitiesLoadFailure<AccountEntity>('AccountsLoadedException');
    }
    if (rplBloc != null) {
      _log.fine('RplStarted from AccountEntitiesLoaded');
      rplBloc!.add(const RplStarted());
    }
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEntitiesAddedToState(
      EntitiesAdded<AccountEntity> event) {
    return super
        .mapEntitiesAddedToState(event)
        .asyncMap(_determineCurrentAccount());
  }

  @override
  Stream<EntitiesState<AccountEntity>> mapEntitiesUpdatedToState(
      EntitiesUpdated<AccountEntity> event) {
    return super
        .mapEntitiesUpdatedToState(event)
        .asyncMap(_determineCurrentAccount());
  }

  // todo: test to make sure a current account gets set
  _determineCurrentAccount() => (EntitiesState<AccountEntity> nextState) async {
        if (nextState is EntitiesLoadSuccess<AccountEntity>) {
          var active =
              nextState.items.where((entity) => !entity.deleted).toList();
          if (active.isNotEmpty) {
            try {
              final updatedCurrentAccount = active
                  .firstWhere((account) => account.id == currentAccount.id);
              await currentAccount.setEntity(updatedCurrentAccount);
            } on StateError {
              await currentAccount.setEntity(active[0]);
            }
          } else {
            _log.fine('No active account. Setting currentAccount to null.');
            currentAccount.setAccount(null);
          }
        }
        return nextState;
      };

  @override
  void subscribeToAuthChange() {
    _log.fine('$runtimeType.subscribeToAuthChange');
    final auth = di.get<AuthBloc>();
    authSubscription = auth.stream.listen((authState) {
      if (authState is LoginSuccess) {
        if (state is! EntitiesLoadInProgress<AccountEntity>) {
          add(EntitiesLoaded<AccountEntity>());
        }
      } else if (authState is NoAuth) {
        _log.fine('authStat is NoAuth. Setting currentAccount to null.');
        currentAccount.setAccount(null);
      }
    });
  }

  @override
  Future<void> close() async {
    connectionSubscription?.cancel();
    accountSelectedSubscription.cancel();
    return super.close();
  }

  @override
  List<AccountEntity> toSorted(Iterable<AccountEntity> entities) {
    return entities.toSet().sortedBy((it) => it.name);
  }

  @override
  Future<Iterable<AccountEntity>> toModels(Iterable<AccountEntity> entities) {
    return Future.value(entities);
  }
}
