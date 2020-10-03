import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:repository_core/repository_core.dart';

import 'verses_event.dart';
import 'verses_state.dart';

class VersesBloc extends Bloc<VersesEvent, VersesState> {
  final VersesRepository  versesRepository;

  VersesBloc({@required this.versesRepository}) : super(VersesLoadInProgress());

  @override
  Stream<VersesState> mapEventToState(VersesEvent event) async* {
    if (event is VersesLoaded) {
      yield* _mapVersesLoadedToState();
    } else if (event is VerseAdded) {
      yield* _mapVerseAddedToState(event);
    } else if (event is VerseUpdated) {
      yield* _mapVerseUpdatedToState(event);
    } else if (event is VerseDeleted) {
      yield* _mapVerseDeletedToState(event);
    } else if (event is ToggleAll) {
      yield* _mapToggleAllToState();
    } else if (event is ClearCompleted) {
      yield* _mapClearCompletedToState();
    }
  }

  Stream<VersesState> _mapVersesLoadedToState() async* {
    try {
      final verses = await versesRepository.loadVerses();
      yield VersesLoadSuccess(verses);
    } catch (_) {
      yield VersesLoadFailure();
    }
  }

  Stream<VersesState> _mapVerseAddedToState(VerseAdded event) async* {
    if (state is VersesLoadSuccess) {
      final updatedVerses = List<Verse>.from((state as VersesLoadSuccess).verses)
        ..add(event.verse);
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapVerseUpdatedToState(VerseUpdated event) async* {
    if (state is VersesLoadSuccess) {
      final updatedVerses = (state as VersesLoadSuccess).verses.map((verse) {
        return verse.id == event.verse.id ? event.verse : verse;
      }).toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapVerseDeletedToState(VerseDeleted event) async* {
    if (state is VersesLoadSuccess) {
      final updatedVerses = (state as VersesLoadSuccess)
          .verses
          .where((verse) => verse.id != event.verse.id)
          .toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapToggleAllToState() async* {
    if (state is VersesLoadSuccess) {
      final allSelected =
          (state as VersesLoadSuccess).verses.every((verse) => verse.selected);
      final updatedVerses = (state as VersesLoadSuccess)
          .verses
          .map((verse) => verse.copyWith(selected: !allSelected))
          .toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapClearCompletedToState() async* {
    if (state is VersesLoadSuccess) {
      final updatedVerses =
          (state as VersesLoadSuccess).verses.where((verse) => !verse.selected).toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Future _saveVerses(List<Verse> verses) {
    return versesRepository.saveVerses(verses);
  }
}
