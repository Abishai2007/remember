part of 'collections_bloc.dart';

class CollectionsState extends Equatable {
  final Status fetchStatus;
  final List<Collection> collections;
  final Query query;
  final bool hasReachedMax;
  final int offset;
  final int limit; // You can set a default limit or make it configurable

  const CollectionsState({
    this.collections = const <Collection>[],
    this.fetchStatus = Status.none,
    this.query = const Query(), // todo: use account language
    this.hasReachedMax = false,
    this.offset = 0,
    this.limit = 20, // Default limit, adjust as needed
  });

  @override
  List<Object?> get props => [collections, fetchStatus, query, hasReachedMax, offset, limit];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'fetchStatus: $fetchStatus, hasReachedMax: $hasReachedMax, offset: $offset, limit: $limit, query: $query }';

  CollectionsState copyWith({
    List<Collection>? collections,
    Status? fetchStatus,
    Query? query,
    bool? hasReachedMax,
    int? offset,
    int? limit,
  }) {
    return CollectionsState(
      collections: collections ?? this.collections,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      query: query ?? this.query,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }
}
