import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:repository_core/repository_core.dart';

abstract class CollectionDetailsEvent<T extends Entity> extends Equatable {
  const CollectionDetailsEvent();

  @override
  List<Object> get props => [];
}


class CollectionDetailsLoaded<T extends Entity> extends CollectionDetailsEvent<T> {
  final Collection collection;

  const CollectionDetailsLoaded(this.collection);

  @override
  List<Object> get props => [collection];
}