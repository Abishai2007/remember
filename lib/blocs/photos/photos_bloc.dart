import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

import 'package:remem_me/models/photos/photos.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/photos_service.dart';

part 'photos_event.dart';

part 'photos_state.dart';

class PhotosBloc extends Bloc<PhotosEvent, PhotosState> {
  final PhotosService service;

  /// Event transformer that applies different strategies per event type:
  /// - PhotosInitiated (search): debounce 300ms (wait for typing to stop)
  /// - PhotosFetched (pagination): throttle 100ms (act immediately, ignore spam)
  EventTransformer<PhotosEvent> _eventTransformer() {
    return (events, mapper) {
      final searchEvents = events
          .where((event) => event is PhotosInitiated)
          .debounceTime(const Duration(milliseconds: 300));
      final paginationEvents = events
          .where((event) => event is PhotosFetched)
          .throttleTime(const Duration(milliseconds: 100));
      return MergeStream([searchEvents, paginationEvents]).flatMap(mapper);
    };
  }

  PhotosBloc(this.service) : super(const PhotosState()) {
    on<PhotosEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (PhotosState result) => result),
        transformer: _eventTransformer());
  }

  Stream<PhotosState> mapEventToState(PhotosEvent event) async* {
    if (event is PhotosInitiated) {
      yield* _mapPhotosInitiatedToState(event);
    } else if (event is PhotosFetched) {
      yield* _mapPhotosFetchedToState(event);
    }
  }

  Stream<PhotosState> _mapPhotosInitiatedToState(PhotosInitiated event) async* {
    try {
      yield const PhotosState();
      final batch = event.search == null
          ? await service.fetchRandomPhotos()
          : await service.fetchSearchPhotos(event.search!);
      yield PhotosState(
        fetchStatus: Status.done,
        search: event.search,
        photos: batch.photos,
        hasReachedMax: service.hasReachedMax(batch.photos.length, batch.total),
      );
    } on Exception {
      yield state.copyWith(fetchStatus: Status.broken);
    }
  }

  Stream<PhotosState> _mapPhotosFetchedToState(PhotosFetched event) async* {
    if (state.hasReachedMax || state.fetchStatus == Status.active) {
      yield state;
    } else {
      try {
        yield state.copyWith(fetchStatus: Status.active);
        final batch =
            await service.fetchPhotos(state.search, offset: state.photos.length);
        final allPhotos = List.of(state.photos)..addAll(batch.photos);
        yield batch.photos.isEmpty
            ? state.copyWith(fetchStatus: Status.done, hasReachedMax: true)
            : state.copyWith(
                fetchStatus: Status.done,
                photos: allPhotos,
                hasReachedMax: service.hasReachedMax(allPhotos.length, batch.total));
      } on Exception {
        yield state.copyWith(fetchStatus: Status.broken);
      }
    }
  }
}
