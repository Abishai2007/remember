import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';


// todo: move business logic to service
class VersesBloc extends Bloc<VersesEvent, VersesState> {
  final LocalStorageRepository versesRepository;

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
    } else if (event is ClearDue) {
      yield* _mapClearDueToState();
    }
  }

  Stream<VersesState> _mapVersesLoadedToState() async* {
    try {
      final verses = await this.versesRepository.loadVerses();
      yield VersesLoadSuccess(
        verses,
      );
    } catch (_) {
      yield VersesLoadFailure();
    }
  }

  Stream<VersesState> _mapVerseAddedToState(VerseAdded event) async* {
    if (state is VersesLoadSuccess) {
      final List<Verse> updatedVerses =
          List.from((state as VersesLoadSuccess).verses)..add(event.verse);
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapVerseUpdatedToState(VerseUpdated event) async* {
    if (state is VersesLoadSuccess) {
      final List<Verse> updatedVerses =
          (state as VersesLoadSuccess).verses.map((verse) {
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
      final allDue =
          (state as VersesLoadSuccess).verses.every((verse) => verse.due);
      final List<Verse> updatedVerses = (state as VersesLoadSuccess)
          .verses
          .map((verse) => verse.copyWith(due: !allDue))
          .toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Stream<VersesState> _mapClearDueToState() async* {
    if (state is VersesLoadSuccess) {
      final List<Verse> updatedVerses = (state as VersesLoadSuccess)
          .verses
          .where((verse) => !verse.due)
          .toList();
      yield VersesLoadSuccess(updatedVerses);
      _saveVerses(updatedVerses);
    }
  }

  Future _saveVerses(List<Verse> verses) {
    return versesRepository.saveVerses(
      verses,
    );
  }
}
