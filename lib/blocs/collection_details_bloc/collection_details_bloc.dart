import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/models/collections/collections.dart';

import 'collection_details.dart';

class CollectionDetailsBloc
    extends Bloc<CollectionDetailsEvent, CollectionDetailsState> {

  CollectionDetailsBloc() : super(null);

  @override
  Stream<CollectionDetailsState> mapEventToState(CollectionDetailsEvent event) async* {
    if (event is CollectionDetailsLoaded) {
      yield* mapCollectionDetailsLoadedToState(event);
    }
  }

  Stream<CollectionDetailsState> mapCollectionDetailsLoadedToState(
      CollectionDetailsLoaded event) async* {
    yield CollectionDetailsState(
      event.collection,
      status: FetchStatus.INITIAL
    );
    // todo: load verses and yield Success/Failure
  }

}
