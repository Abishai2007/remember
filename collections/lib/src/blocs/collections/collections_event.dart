part of 'collections_bloc.dart';

abstract class CollectionsEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class CollectionsFetched extends CollectionsEvent {}

