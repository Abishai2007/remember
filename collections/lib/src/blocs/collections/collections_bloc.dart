import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../collections.dart';
import 'collections.dart';

class CollectionsBloc extends Bloc<CollectionsEvent, CollectionsState> {
  final CollectionsRepository repository;

  CollectionsBloc(
      {@required this.repository})
      : super(CollectionsState());

  @override
  Stream<CollectionsState> mapEventToState(CollectionsEvent event) async* {
    if (event is CollectionsInitiated) {
      yield* mapCollectionsInitiatedToState(event);
    } else if (event is CollectionsLoaded) {
      yield* mapCollectionsLoadedToState(event);
    }
  }

  Stream<CollectionsState> mapCollectionsInitiatedToState(
      CollectionsInitiated event) async* {
    repository.load().then((collections) => add(
        CollectionsLoaded(
            collections))); // todo: add Error event -> CollectionsLoadFailure()
    yield state.copyWith(isLoading: true);
  }

  Stream<CollectionsState> mapCollectionsLoadedToState(
      CollectionsLoaded event) async* {
    yield state.copyWith(isLoading: false, collections: state.collections + event.collections);
  }
}
