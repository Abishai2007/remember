import 'package:equatable/equatable.dart';

import '../../../collections.dart';

enum FetchStatus { INITIAL, SUCCESS, FAILURE }

class CollectionsState extends Equatable {
  final FetchStatus fetchStatus;
  final List<Collection> collections;
  final bool hasReachedMax;

  const CollectionsState(
      {this.collections = const <Collection>[],
      this.fetchStatus = FetchStatus.INITIAL,
      this.hasReachedMax = false});

  @override
  List<Object> get props => [collections, fetchStatus, hasReachedMax];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'isLoading: $fetchStatus, hasReachedMax: $hasReachedMax }';

  CollectionsState copyWith({
    List<Collection> collections,
    FetchStatus fetchStatus,
    bool hasReachedMax,
  }) {
    return CollectionsState(
      collections: collections ?? this.collections,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}