import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository_core/repository_core.dart';

import 'collection_verses.dart';

class CollectionVersesBloc
    extends Bloc<CollectionVersesEvent, CollectionVersesState> {
  final CollectionService service;

  CollectionVersesBloc(this.service)
      : super(CollectionVersesState());

  @override
  Stream<CollectionVersesState> mapEventToState(
      CollectionVersesEvent event) async* {
    if (event is CollectionVersesLoaded) {
      yield* mapCollectionVersesLoadedToState(event);
    }
  }

  Stream<CollectionVersesState> mapCollectionVersesLoadedToState(
      CollectionVersesLoaded event) async* {
    List<VerseEntity> verses = await service.fetchCollection(event.collection.id);
    yield CollectionVersesState(status: FetchStatus.SUCCESS, verses: verses);
  }
}
