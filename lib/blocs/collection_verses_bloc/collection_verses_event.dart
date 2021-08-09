import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';

abstract class CollectionVersesEvent extends Equatable {
  const CollectionVersesEvent();

  @override
  List<Object?> get props => [];
}

class CollectionVersesLoaded extends CollectionVersesEvent {
  final Collection collection;

  const CollectionVersesLoaded(this.collection);

  @override
  List<Object?> get props => [collection];
}
