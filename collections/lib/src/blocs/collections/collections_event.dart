import 'package:equatable/equatable.dart';

import '../../../collections.dart';

abstract class CollectionsEvent extends Equatable {
  const CollectionsEvent();

  @override
  List<Object> get props => [];
}


class CollectionsInitiated extends CollectionsEvent {
  CollectionsInitiated();
}


class CollectionsLoaded extends CollectionsEvent {
  final List<Collection> collections;

  const CollectionsLoaded([this.collections = const []]);

  @override
  List<Object> get props => [collections];

  @override
  String toString() => 'CollectionsLoaded { collections: ${collections.length} }';
}


