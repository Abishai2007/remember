part of 'photos_bloc.dart';

abstract class PhotosEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class PhotosInitiated extends PhotosEvent {
  final Query query;

  PhotosInitiated(this.query);

  @override
  List<Object?> get props => [query];

  @override
  String toString() => 'PhotosInitiated { query: $query }';
}

class PhotosSearchInitiated extends PhotosEvent {}

class PhotosSearchUpdated extends PhotosEvent {
  final String search;

  PhotosSearchUpdated(this.search);

  @override
  List<Object?> get props => [search];

  @override
  String toString() => 'PhotosSearchUpdated { search: $search }';
}

class PhotosFetched extends PhotosEvent {}
