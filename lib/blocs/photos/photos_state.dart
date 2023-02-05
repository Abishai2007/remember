part of 'photos_bloc.dart';

class PhotosState extends Equatable {
  final List<Photo> photos;
  final Status fetchStatus;
  final bool hasReachedMax;
  final Query query;
  final int page;

  const PhotosState(
      {this.photos = const <Photo>[],
      this.fetchStatus = Status.none,
      this.hasReachedMax = false,
      this.query = const Query(),
      this.page = 0});

  @override
  List<Object?> get props => [photos, fetchStatus, hasReachedMax, query, page];

  PhotosState copyWith({
    List<Photo>? photos,
    Status? fetchStatus,
    bool? hasReachedMax,
    Query? query,
    int? page,
  }) {
    return PhotosState(
      photos: photos ?? this.photos,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      query: query ?? this.query,
      page: page ?? this.page,
    );
  }
}
