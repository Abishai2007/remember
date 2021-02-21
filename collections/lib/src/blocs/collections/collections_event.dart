import 'package:equatable/equatable.dart';

abstract class CollectionsEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class CollectionsFetched extends CollectionsEvent {}

