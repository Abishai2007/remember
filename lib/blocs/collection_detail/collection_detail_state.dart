import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';

abstract class CollectionDetailState extends Equatable {
  const CollectionDetailState();

  @override
  List<Object?> get props => [];
}

class CollectionDetailInitialState extends CollectionDetailState {}

class CollectionDetailLoadInProgress extends CollectionDetailState {
  final int id;

  const CollectionDetailLoadInProgress(this.id);

  @override
  List<Object?> get props => [id];
}

class CollectionDetailLoadSuccess extends CollectionDetailState {
  final Collection collection;
  final bool isUpdating;
  final bool loadingVerses;
  final int versesLoaded;
  final int totalVerses;

  const CollectionDetailLoadSuccess(
    this.collection, {
    this.isUpdating = false,
    this.loadingVerses = false,
    this.versesLoaded = 0,
    this.totalVerses = 0,
  });

  @override
  List<Object?> get props => [collection, isUpdating, loadingVerses, versesLoaded, totalVerses];

  CollectionDetailLoadSuccess copyWith({
    Collection? collection,
    bool? isUpdating,
    bool? loadingVerses,
    int? versesLoaded,
    int? totalVerses,
  }) =>
      CollectionDetailLoadSuccess(
        collection ?? this.collection,
        isUpdating: isUpdating ?? this.isUpdating,
        loadingVerses: loadingVerses ?? this.loadingVerses,
        versesLoaded: versesLoaded ?? this.versesLoaded,
        totalVerses: totalVerses ?? this.totalVerses,
      );
}

// todo: general failure state mixin
class CollectionDetailLoadFailure extends CollectionDetailState {
  final String errorMessage;

  const CollectionDetailLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];

  @override
  String toString() {
    return 'CollectionDetailLoadFailure { errorMessage: $errorMessage }';
  }
}
