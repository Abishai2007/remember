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
    this.query = const Query(), // todo: use account language
  });

  @override
  List<Object?> get props => [
        collections,
        fetchStatus,
        nextCursor,
        previousCursor,
        query,
      ];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'fetchStatus: $fetchStatus, nextCursor: $nextCursor, query: $query }';

  CollectionsState copyWith({
    List<Collection>? collections,
    Status? fetchStatus,
    String? nextCursor,
    String? previousCursor,
    Query? query,
    List<String> nullValues = const [],
  }) {
    return CollectionsState(
      collections: collections ?? this.collections,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      nextCursor: nextCursor ??
          (nullValues.contains('nextCursor') ? null : this.nextCursor),
      previousCursor: previousCursor ??
          (nullValues.contains('previousCursor') ? null : this.previousCursor),
      query: query ?? this.query,
    );
  }
}
