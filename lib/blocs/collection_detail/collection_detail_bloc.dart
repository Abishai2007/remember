import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:remem_me/services/collection_service.dart';

import 'collection_detail.dart';

class CollectionDetailBloc
    extends Bloc<CollectionDetailEvent, CollectionDetailState> {
  final CollectionService service;

  CollectionDetailBloc(this.service) : super(InitialCollectionDetailState()) {
    registerEvents();
  }

  void registerEvents() {
    on<CollectionDetailLoaded>((event, emit) => emit.forEach(
        mapCollectionDetailLoadedToState(event),
        onData: (CollectionDetailState result) => result));
  }

  Stream<CollectionDetailState> mapCollectionDetailLoadedToState(
      CollectionDetailLoaded event) async* {
    final collection = await service.fetchCollection(event.id);
    yield CollectionDetailLoadSuccess(collection);
  }
}
