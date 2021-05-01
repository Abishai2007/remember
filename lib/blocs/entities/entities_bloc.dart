import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:message_core/message_core.dart';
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
    if (event is EntitiesLoaded<T>) {
      yield* mapEntitiesLoadedToState(event);
    } else if (event is EntitiesAdded<T>) {
      yield* mapEntitiesAddedToState(event);
    } else if (event is EntitiesUpdated<T>) {
      yield* mapEntitiesUpdatedToState(event);
    }
  }

  Stream<EntitiesState<T>> mapEntitiesLoadedToState(
      EntitiesLoaded<T> event) async* {
    yield EntitiesLoadInProgress();
    try {
      var entities = await repository.readList(account: event.account?.id);
      yield EntitiesLoadSuccess<T>(entities);
    } on RepositoryException {
      yield EntitiesLoadFailure<T>('RemoteException');
    }
  }

  Stream<EntitiesState<T>> mapEntitiesAddedToState(
      EntitiesAdded<T> event) async* {
    if (state is EntitiesLoadSuccess<T>) {
      final List<T> updatedEntities =
          (state as EntitiesLoadSuccess<T>).entities + event.entities;
      yield EntitiesLoadSuccess<T>(updatedEntities);
      if (event.persist) repository.createList(event.entities);
    }
  }

  Stream<EntitiesState<T>> mapEntitiesUpdatedToState(
      EntitiesUpdated<T> event) async* {
    if (state is EntitiesLoadSuccess<T> && event.entities.isNotEmpty) {
      final List<T> allEntities = (state as EntitiesLoadSuccess<T>)
          .entities
          .map((original) =>
              event.entities.firstWhere((updated) => updated.id == original.id,
                  orElse: () => null) ??
              original)
          .where((entity) => !entity.deleted)
          .toList();
      yield EntitiesLoadSuccess<T>(allEntities);
      if (event.persist) repository.updateList(event.entities);
    }
  }
}
