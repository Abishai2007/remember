import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesBloc<T extends Entity, R extends EntitiesRepository>
    extends Bloc<EntitiesEvent<T>, EntitiesState<T>> {
  final R repository;

  EntitiesBloc(
      {@required this.repository, @required EntitiesState initialState})
      : super(initialState);

  @override
  Stream<EntitiesState<T>> mapEventToState(EntitiesEvent<T> event) async* {
    if (event is EntitiesInitiated<T>) {
      yield* mapEntitiesInitiatedToState(event);
    } else if (event is EntitiesLoaded<T>) {
      yield* mapEntitiesLoadedToState(event);
    } else if (event is EntityAdded) {
      yield* _mapEntityAddedToState(event);
    } else if (event is EntityUpdated) {
      yield* _mapEntityUpdatedToState(event);
    } else if (event is EntitiesUpdated) {
      yield* _mapEntitiesUpdatedToState(event);
    } else if (event is EntityDeleted) {
      yield* _mapEntityDeletedToState(event);
    }
  }

  Stream<EntitiesState<T>> mapEntitiesInitiatedToState(
      EntitiesInitiated<T> event) async* {
    repository.load(account: event.account).then((entities) =>
        add(EntitiesLoaded(entities)));  // todo: add Error event -> EntitiesLoadFailure()
    yield EntitiesLoadInProgress();
  }

  Stream<EntitiesState<T>> mapEntitiesLoadedToState(
      EntitiesLoaded<T> event) async* {
      yield EntitiesLoadSuccess<T>(
        event.entities,
      );
  }

  Stream<EntitiesState<T>> _mapEntityAddedToState(EntityAdded<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities =
      List.from((state as EntitiesLoadSuccess<T>).entities)
        ..add(event.entity);
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.save(updatedEntities); // todo: 'save' added entity only
    }
  }

  Stream<EntitiesState<T>> _mapEntityUpdatedToState(
      EntityUpdated<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities =
      (state as EntitiesLoadSuccess<T>).entities.map((entity) {
        return entity.id == event.entity.id ? event.entity : entity;
      }).toList();
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.update(event.entity);
    }
  }

  Stream<EntitiesState<T>> _mapEntitiesUpdatedToState(
      EntitiesUpdated<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities = (state as EntitiesLoadSuccess<T>)
          .entities
          .map((original) =>
      event.entities.firstWhere((updated) => updated.id == original.id,
          orElse: () => null) ??
          original)
          .toList();
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.save(event.entities);
    }
  }

  Stream<EntitiesState<T>> _mapEntityDeletedToState(
      EntityDeleted<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final updatedEntities = (state as EntitiesLoadSuccess<T>)
          .entities
          .where((entity) => entity.id != event.entity.id)
          .toList();
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.save(updatedEntities); // todo: 'save' deleted entities only
    }
  }
}
