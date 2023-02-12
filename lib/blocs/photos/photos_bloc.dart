import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:rxdart/rxdart.dart';

import 'package:remem_me/models/photos/photos.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/photos_service.dart';

part 'photos_event.dart';
part 'photos_state.dart';

class PhotosBloc extends Bloc<PhotosEvent, PhotosState> {
  final PhotosService service;

  EventTransformer<PhotosEvent> debounce<PhotosEvent>() {
    return (events, mapper) =>
        events.debounceTime(const Duration(milliseconds: 500)).flatMap(mapper);
  }

  PhotosBloc(this.service) : super(const PhotosState()) {
    on<PhotosEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (PhotosState result) => result),
        transformer: debounce());
  }

  Stream<PhotosState> mapEventToState(PhotosEvent event) async* {
    debugPrint('mapEventToState: $event');
    if (event is PhotosInitiated) {
      yield* _mapPhotosInitiatedToState(event);
    } else if (event is PhotosSearchInitiated) {
      yield* _mapPhotosSearchInitiatedToState(event);
    } else if (event is PhotosSearchUpdated) {
      yield* _mapPhotosSearchUpdatedToState(event);
    } else if (event is PhotosFetched) {
      yield* _mapPhotosFetchedToState(event);
    }
  }

  Future<PhotoBatch> fetchRandomPhotos() {
    return service.fetchRandomPhotos();
  }

  Future<PhotoBatch> fetchSearchPhotos(Query query) {
    return service.fetchSearchPhotos(query);
  }

  Stream<PhotosState> _mapPhotosInitiatedToState(PhotosInitiated event) async* {
    try {
      yield state.copyWith(fetchStatus: Status.active);
      final batch = await fetchRandomPhotos();
      yield state.copyWith(
        fetchStatus: Status.done,
        query: event.query
            .copyWith(total: batch.total, totalPages: batch.totalPages),
        photos: batch.photos,
        hasReachedMax: service.hasReachedMax(batch.photos.length),
        page: -1,
      );
    } on Exception {
      yield state.copyWith(fetchStatus: Status.broken);
    }
  }

  Stream<PhotosState> _mapPhotosSearchInitiatedToState(
      PhotosSearchInitiated event) async* {
    try {
      yield state.copyWith(fetchStatus: Status.active);
      final batch = await fetchSearchPhotos(state.query);
      yield state.copyWith(
        fetchStatus: Status.done,
        query: state.query
            .copyWith(total: batch.total, totalPages: batch.totalPages),
        photos: batch.photos,
        hasReachedMax: service.hasReachedMax(batch.photos.length),
        page: 1,
      );
    } on Exception {
      yield state.copyWith(fetchStatus: Status.broken);
    }
  }

  Stream<PhotosState> _mapPhotosSearchUpdatedToState(
      PhotosSearchUpdated event) async* {
    try {
      yield state.copyWith(
        query: state.query.copyWith(search: event.search),
      );
    } on Exception {
      yield state.copyWith(fetchStatus: Status.broken);
    }
  }

  Stream<PhotosState> _mapPhotosFetchedToState(PhotosFetched event) async* {
    debugPrint('_mapPhotosFetchedToState: $state');
    if (state.hasReachedMax || state.page == state.query.totalPages) {
      yield state;
    } else {
      try {
        yield state.copyWith(fetchStatus: Status.active);
        final batch =
            await service.fetchPhotos(state.query, page: (state.page + 1));
        yield batch.photos.isEmpty
            ? state.copyWith(hasReachedMax: true)
            : state.copyWith(
                query: state.query
                    .copyWith(total: batch.total, totalPages: batch.totalPages),
                fetchStatus: Status.done,
                photos: List.of(state.photos)..addAll(batch.photos),
                page: state.query.search == null ? state.page : state.page + 1,
                hasReachedMax: service.hasReachedMax(state.photos.length));
      } on Exception {
        yield state.copyWith(fetchStatus: Status.broken);
      }
    }
  }
}
