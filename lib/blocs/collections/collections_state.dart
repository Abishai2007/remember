part of 'collections_bloc.dart';

class CollectionsState extends Equatable {
  final Status fetchStatus;
  final List<Collection> collections;
  final String? nextCursor;
  final String? previousCursor;
  final Query query;

  const CollectionsState({
    this.collections = const <Collection>[],
    this.fetchStatus = Status.none,
    this.nextCursor,
    this.previousCursor,
    this.query = const Query(),  // todo: use account language
  });

  bool get hasReachedMax => nextCursor == null && collections.isNotEmpty;

  @override
  List<Object?> get props => [collections, fetchStatus, nextCursor, previousCursor, query];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'fetchStatus: $fetchStatus, hasReachedMax: $hasReachedMax, nextCursor: $nextCursor, query: $query }';

  CollectionsState copyWith({
    List<Collection>? collections,
    Status? fetchStatus,
    String? nextCursor,
    String? previousCursor,
    Query? query,
  }) {
    return CollectionsState(
        collections: collections ?? this.collections,
        fetchStatus: fetchStatus ?? this.fetchStatus,
        nextCursor: nextCursor ?? this.nextCursor,
        previousCursor: previousCursor ?? this.previousCursor,
        query: query ?? this.query,
    );
  }
}
