import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:repository_core/repository_core.dart';

abstract class CollectionVersesEvent<T extends Entity> extends Equatable {
  const CollectionVersesEvent();

  @override
  List<Object> get props => [];
}


class CollectionVersesLoaded<T extends Entity> extends CollectionVersesEvent<T> {
  final Collection collection;

  const CollectionVersesLoaded(this.collection);

  @override
  List<Object> get props => [collection];
}