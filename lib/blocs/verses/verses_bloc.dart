// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/repository/verse_repository.dart';

class VersesBloc extends Bloc<VersesEvent, VersesState> {
  final VerseRepository verseRepository;

  VersesBloc({@required this.verseRepository});

  @override
  VersesState get initialState => VersesLoading();

  @override
  Stream<VersesState> mapEventToState(VersesEvent event) async* {
    if (event is LoadVerses) {
      yield* _mapLoadVersesToState();
    } else if (event is AddVerse) {
      yield* _mapAddVerseToState(event);
    } else if (event is UpdateVerse) {
      yield* _mapUpdateVerseToState(event);
    } else if (event is DeleteVerse) {
      yield* _mapDeleteVerseToState(event);
    } else if (event is ToggleAll) {
      yield* _mapToggleAllToState();
    } else if (event is ClearCompleted) {
      yield* _mapClearCompletedToState();
    }
  }

  Stream<VersesState> _mapLoadVersesToState() async* {
    try {
      final verses = await verseRepository.loadVerses();
      yield VersesLoaded(verses);
    } catch (_) {
      yield VersesNotLoaded();
    }
  }

  Stream<VersesState> _mapAddVerseToState(AddVerse event) async* {
    if (state is VersesLoaded) {
      final updatedVerses = List<Verse>.from((state as VersesLoaded).verses)
        ..add(event.verse);
      yield VersesLoaded(updatedVerses);
      await _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapUpdateVerseToState(UpdateVerse event) async* {
    if (state is VersesLoaded) {
      final updatedVerses = (state as VersesLoaded).verses.map((verse) {
        return verse.id == event.updatedVerse.id ? event.updatedVerse : verse;
      }).toList();
      yield VersesLoaded(updatedVerses);
      await _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapDeleteVerseToState(DeleteVerse event) async* {
    if (state is VersesLoaded) {
      final updatedVerses = (state as VersesLoaded)
          .verses
          .where((verse) => verse.id != event.verse.id)
          .toList();
      yield VersesLoaded(updatedVerses);
      await _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapToggleAllToState() async* {
    if (state is VersesLoaded) {
      final allComplete =
          (state as VersesLoaded).verses.every((verse) => verse.selected);
      final updatedVerses = (state as VersesLoaded)
          .verses
          .map((verse) => verse.copyWith(selected: !allComplete))
          .toList();
      yield VersesLoaded(updatedVerses);
      await _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapClearCompletedToState() async* {
    if (state is VersesLoaded) {
      final updatedVerses =
          (state as VersesLoaded).verses.where((verse) => !verse.selected).toList();
      yield VersesLoaded(updatedVerses);
      await _saveVerses(updatedVerses);
    }
  }

  Future _saveVerses(List<Verse> verses) {
    return verseRepository.saveVerses(verses);
  }
}
