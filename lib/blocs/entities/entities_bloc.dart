import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesBloc<T extends Entity, R extends EntitiesRepository>
    extends Bloc<EntitiesEvent, EntitiesState> {
  final R repository;

  EntitiesBloc(
      {@required this.repository, @required EntitiesState initialState})
      : super(initialState);

  @override
  Stream<EntitiesState> mapEventToState(EntitiesEvent event) async* {
    if (event is EntitiesLoaded) {
      yield* _mapEntitiesLoadedToState();
    } else if (event is EntityAdded) {
      yield* _mapEntityAddedToState(event);
    } else if (event is EntityUpdated) {
      yield* _mapEntityUpdatedToState(event);
    } else if (event is EntityDeleted) {
      yield* _mapEntityDeletedToState(event);
    }
  }

  Stream<EntitiesState> _mapEntitiesLoadedToState() async* {
    try {
      final entities = await this.repository.load();
      yield EntitiesLoadSuccess(
        entities,
      );
    } catch (_) {
      yield EntitiesLoadFailure();
    }
  }

  Stream<EntitiesState> _mapEntityAddedToState(EntityAdded event) async* {
    if (state is EntitiesLoadSuccess) {
      final List<Entity> updatedEntities =
          List.from((state as EntitiesLoadSuccess).entities)..add(event.entity);
      yield EntitiesLoadSuccess(updatedEntities);
      _saveEntities(updatedEntities);
    }
  }

  Stream<EntitiesState> _mapEntityUpdatedToState(EntityUpdated event) async* {
    if (state is EntitiesLoadSuccess) {
      final List<Entity> updatedEntities =
          (state as EntitiesLoadSuccess).entities.map((entity) {
        return entity.id == event.entity.id ? event.entity : entity;
      }).toList();
      yield EntitiesLoadSuccess(updatedEntities);
      _saveEntities(updatedEntities);
    }
  }

  Stream<EntitiesState> _mapEntityDeletedToState(EntityDeleted event) async* {
    if (state is EntitiesLoadSuccess) {
      final updatedEntities = (state as EntitiesLoadSuccess)
          .entities
          .where((entity) => entity.id != event.entity.id)
          .toList();
      yield EntitiesLoadSuccess(updatedEntities);
      _saveEntities(updatedEntities);
    }
  }

  Future _saveEntities(List<T> entities) {
    return repository.save(
      entities,
    );
  }
}
