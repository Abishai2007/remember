part of 'collections_bloc.dart';

class CollectionsState extends Equatable {
  final Status fetchStatus;
  final List<Collection> collections;
  final String? nextCursor;
  final String? previousCursor;
  final Query query;
  final bool hasReachedMax;

  const CollectionsState({
    this.collections = const <Collection>[],
    this.fetchStatus = Status.none,
    this.nextCursor,
    this.previousCursor,
    this.query = const Query(),  // todo: use account language
    this.hasReachedMax = false,
  });

  @override
  List<Object?> get props => [collections, fetchStatus, nextCursor, previousCursor, query, hasReachedMax];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'fetchStatus: $fetchStatus, hasReachedMax: $hasReachedMax, nextCursor: $nextCursor, query: $query }';

  CollectionsState copyWith({
    List<Collection>? collections,
    Status? fetchStatus,
    String? nextCursor,
    String? previousCursor,
    Query? query,
    bool? hasReachedMax,
  }) {
    return CollectionsState(
        collections: collections ?? this.collections,
        fetchStatus: fetchStatus ?? this.fetchStatus,
        nextCursor: nextCursor ?? this.nextCursor,
        previousCursor: previousCursor ?? this.previousCursor,
        query: query ?? this.query,
        hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}
