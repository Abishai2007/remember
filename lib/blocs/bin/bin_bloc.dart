import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:meta/meta.dart';
import 'package:repository_core/repository_core.dart';

import 'bin.dart';

class BinBloc extends Bloc<BinEvent, BinState> {
  final Map<Type, EntitiesRepository> repositories;

  BinBloc({@required this.repositories, @required BinState initialState})
      : super(initialState);

  @override
  Stream<BinState> mapEventToState(BinEvent event) async* {
    if (event is BinLoaded) {
      yield* mapBinLoadedToState(event);
    } else if (event is Shredded) {
      yield* mapShreddedToState(event);
    } else if (event is Restored) {
      yield* mapRestoredToState(event);
    } else if (event is WasteSelected) {
      yield* mapWasteSelectedToState(event);
    } else if (event is WasteSelected) {
      yield* mapAllWasteSelectedToState();
    } else if (event is WasteSelected) {
      yield* mapNoWasteSelectedToState();
    }
  }

  Stream<BinState> mapBinLoadedToState(BinLoaded event) async* {
    yield BinLoadInProgress();
    try {
      var entities = <Entity>[];
      for(var repository in repositories.values) {
        entities += await repository.readList(
            account: event.account?.id, deleted: true); // todo: readDeleted
        print('Deleted entities: ' + entities.toString());
      }
      yield BinLoadSuccess(entities);
    } on MessageException {
      yield BinLoadFailure('RemoteException');
    }
  }

  Stream<BinState> mapShreddedToState(Shredded event) async* {
    final _state = state;
    if (_state is BinLoadSuccess) {
      yield _state.copyWith(isUpdating: true);
      event.entities.forEach((entity) async {
        await repositories[entity.runtimeType].delete(entity);
      });
      yield BinLoadSuccess(_reducedList(event.entities));
    }
  }

  Stream<BinState> mapRestoredToState(Restored event) async* {
    final _state = state;
    if (_state is BinLoadSuccess) {
      yield _state.copyWith(isUpdating: true);
      event.entities.forEach((entity) async {
        await repositories[entity.runtimeType]
            .update(entity.copyWith(deleted: false));
      });
      yield BinLoadSuccess(_reducedList(event.entities));
    }
  }

  Stream<BinState> mapWasteSelectedToState(WasteSelected event) async* {
    final _state = state;
    if (_state is BinLoadSuccess) {
      if (_state.selection.keys.contains(event.entity.id)) {
        final reducedSelection = Map.fromIterable(_state.selection.entries
            .where((entry) => entry.key != event.entity.id));
        yield _state.copyWith(selection: reducedSelection);
      } else {
        final expandedSelection = Map.of(_state.selection);
        expandedSelection[event.entity.id] = event.entity;
        yield _state.copyWith(selection: expandedSelection);
      }
    }
  }

  Stream<BinState> mapAllWasteSelectedToState() async* {
    final _state = state;
    if (_state is BinLoadSuccess) {
      yield _state.copyWith(
          selection: Map.fromEntries(
              _state.entities.map((entity) => MapEntry(entity.id, entity))));
    }
  }

  Stream<BinState> mapNoWasteSelectedToState() async* {
    final _state = state;
    if (_state is BinLoadSuccess) {
      yield _state.copyWith(selection: const {});
    }
  }

  List<Entity> _reducedList(List<Entity> entities) {
    return (state as BinLoadSuccess)
        .entities
        .where((entity) => !entities.contains(entity))
        .toList();
  }
}
