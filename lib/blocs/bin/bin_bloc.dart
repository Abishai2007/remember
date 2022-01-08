import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';
import 'bin.dart';

class BinBloc<T extends Entity> extends Bloc<BinEvent<T>, BinState<T>> {
  final EntitiesRepository<T> repository;
  final EntitiesBloc<T, EntitiesRepository<T>> entitiesBloc;

  BinState<T> same(BinState<T> result) => result;

  BinBloc(
      {required this.repository,
      required this.entitiesBloc,
      required BinState<T> initialState})
      : super(initialState) {
    registerEvents();
  }

  void registerEvents() {
    on<BinLoaded<T>>((event, emit) =>
        emit.forEach(mapBinLoadedToState(event), onData: same));
    on<Shredded<T>>(
        (event, emit) => emit.forEach(mapShreddedToState(), onData: same));
    on<Restored<T>>(
        (event, emit) => emit.forEach(mapRestoredToState(), onData: same));
    on<WasteSelected<T>>((event, emit) =>
        emit.forEach(mapWasteSelectedToState(event), onData: same));
    on<AllWasteSelected<T>>((event, emit) =>
        emit.forEach(mapAllWasteSelectedToState(), onData: same));
    on<NoWasteSelected<T>>((event, emit) =>
        emit.forEach(mapNoWasteSelectedToState(), onData: same));
  }

  Stream<BinState<T>> mapBinLoadedToState(BinLoaded<T> event) async* {
    yield BinLoadInProgress();
    try {
      var entities = await repository.readList(
          accountId: event.account?.id, deleted: true);
      yield BinLoadSuccess<T>(entities);
    } on MessageException {
      yield BinLoadFailure<T>('RemoteException');
    }
  }

  Stream<BinState<T>> mapShreddedToState() async* {
    final BinState<T> _state = state;
    if (_state is BinLoadSuccess<T>) {
      yield _state.copyWith(isUpdating: true);
      await Future.forEach<T>(_state.selection.values, (entity) async {
        await repository.delete(entity);
      });
      yield BinLoadSuccess<T>(_reducedList(_state.selection.values));
    }
  }

  Stream<BinState<T>> mapRestoredToState() async* {
    final BinState<T> _state = state;
    if (_state is BinLoadSuccess<T>) {
      yield _state.copyWith(isUpdating: true);
      final List<T> restoredEntities = _state.selection.values
          .map((entity) => entity.copyWith(deleted: false) as T)
          .toList();
      await repository.updateList(restoredEntities);
      entitiesBloc.add(EntitiesAdded<T>(restoredEntities, persist: false));
      yield BinLoadSuccess(_reducedList(_state.selection.values));
    }
  }

  Stream<BinState<T>> mapWasteSelectedToState(WasteSelected<T> event) async* {
    final BinState<T> _state = state;
    if (_state is BinLoadSuccess<T>) {
      final updatedSelection = Map.of(_state.selection);
      if (_state.selection.keys.contains(event.entity.id)) {
        updatedSelection.remove(event.entity.id);
      } else {
        updatedSelection[event.entity.id] = event.entity;
      }
      yield _state.copyWith(selection: updatedSelection);
    }
  }

  Stream<BinState<T>> mapAllWasteSelectedToState() async* {
    final BinState<T> _state = state;
    if (_state is BinLoadSuccess<T>) {
      yield _state.copyWith(
          selection: Map.fromEntries(
              _state.entities.map((entity) => MapEntry(entity.id, entity))));
    }
  }

  Stream<BinState<T>> mapNoWasteSelectedToState() async* {
    final BinState<T> _state = state;
    if (_state is BinLoadSuccess<T>) {
      yield _state.copyWith(selection: const {});
    }
  }

  List<T> _reducedList(Iterable<T> entities) {
    return (state as BinLoadSuccess<T>)
        .entities
        .where((entity) => !entities.contains(entity))
        .toList();
  }
}
