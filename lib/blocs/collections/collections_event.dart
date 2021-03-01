part of 'collections_bloc.dart';

abstract class CollectionsEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class CollectionsInitiated extends CollectionsEvent {
  final Query query;

  CollectionsInitiated(this.query);

  @override
  List<Object> get props => [query];
}
class CollectionsFetched extends CollectionsEvent {}

