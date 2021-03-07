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
      yield* mapEntityAddedToState(event);
    } else if (event is EntitiesAdded) {
      yield* mapEntitiesAddedToState(event);
    } else if (event is EntityUpdated) {
      yield* mapEntityUpdatedToState(event);
    } else if (event is EntitiesUpdated) {
      yield* mapEntitiesUpdatedToState(event);
    }
  }

  Stream<EntitiesState<T>> mapEntitiesInitiatedToState(
      EntitiesInitiated<T> event) async* {
    repository.load(account: event.account?.id).then((entities) => add(
        EntitiesLoaded(
            entities))); // todo: add Error event -> EntitiesLoadFailure()
    yield EntitiesLoadInProgress();
  }

  Stream<EntitiesState<T>> mapEntitiesLoadedToState(
      EntitiesLoaded<T> event) async* {
    yield EntitiesLoadSuccess<T>(
      event.entities,
    );
  }

  Stream<EntitiesState<T>> mapEntityAddedToState(EntityAdded<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities =
          List.from((state as EntitiesLoadSuccess<T>).entities)
            ..add(event.entity);
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.create(event.entity); // todo: 'save' added entity only
    }
  }

  Stream<EntitiesState<T>> mapEntitiesAddedToState(
      EntitiesAdded<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities =
          (state as EntitiesLoadSuccess<T>).entities + event.entities;
      yield EntitiesLoadSuccess<T>(updatedEntities);
      repository.save(event.entities); // todo: 'save' added entity only
    }
  }

  Stream<EntitiesState<T>> mapEntityUpdatedToState(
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

  Stream<EntitiesState<T>> mapEntitiesUpdatedToState(
      EntitiesUpdated<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> allEntities = (state as EntitiesLoadSuccess<T>)
          .entities
          .map((original) =>
              event.entities.firstWhere((updated) => updated.id == original.id,
                  orElse: () => null) ??
              original)
          .where((entity) => !entity.deleted)
          .toList();
      yield EntitiesLoadSuccess<T>(allEntities);
      repository.save(event.entities);
    }
  }
}
