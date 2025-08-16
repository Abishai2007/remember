import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:logging/logging.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../paths/paths.dart';

class HomeFlashcardService {
  static final _log = Logger('HomeFlashcardService');
  static final HomeFlashcardService _instance = HomeFlashcardService._internal();

  factory HomeFlashcardService() {
    return _instance;
  }

  HomeFlashcardService._internal();

  Future<FlashcardLoaded> toFlashcardLoaded(HomeFlashcardPath path) async {
    var (box, verses) = await findBoxOfVerse(path);
    var index = verses.indexWhere((verse) => verse.id == path.id);
    if (box == VerseBox.KNOWN) {
      final verse = verses.removeAt(index);
      index = 0;
      verses.shuffle();
      final batchSize = I<CurrentAccount>().inverseLimit;
      if (batchSize > 0 && batchSize <= verses.length) {
        verses = verses.sublist(0, batchSize - 1);
      }
      verses.insert(index, verse);
    } else if (box == VerseBox.DUE) {
      final batchSize = I<CurrentAccount>().reviewBatch;
      if (batchSize > 0 && batchSize < verses.length) {
        if (index + batchSize > verses.length) {
          index = index + batchSize - verses.length;
          verses = verses.sublist(verses.length - batchSize, verses.length);
        } else {
          verses = verses.sublist(index, index + batchSize);
          index = 0;
        }
      }
    }
    return FlashcardLoaded(
        verses: verses,
        box: box,
        index: index,
        reverse: false,
        inverse: box == VerseBox.KNOWN);
  }

  Future<(VerseBox?, List<Verse>)> findBoxOfVerse(
      HomeFlashcardPath path) async {
    VerseBox? box;
    List<Verse> verses = [];
    
    // Ensure date is current before verse lookup to prevent race condition
    // after overnight date changes when verses move between boxes
    _log.fine('Ensuring date is current before verse lookup...');
    await DateService().updateToday();
    
    // Trigger DateChanged event to refresh FilteredVersesBloc with current date
    // This ensures verses are re-categorized (KNOWN -> DUE) after date change
    _log.fine('Triggering DateChanged event for BLoC refresh...');
    I<FilteredVersesBloc>().add(DateChanged(DateService().today));
    
    // Allow time for BLoC refresh to complete
    await Future.delayed(Duration(milliseconds: 500));
    _log.fine('Date update and BLoC refresh completed, proceeding with verse lookup');
    
    _log.fine('Looking for verse ID ${path.id} (after date sync)');
    _log.fine('TabBloc isBoxed: ${I<TabBloc>().state.isBoxed}');
    
    if (I<TabBloc>().state.isBoxed) {
      final verseLists = await Future.wait([
        _orderedVerses(I<OrderedVersesNewBloc>()),
        _orderedVerses(I<OrderedVersesDueBloc>()),
        _orderedVerses(I<OrderedVersesKnownBloc>()),
      ]);
      
      _log.fine('Verse counts - NEW: ${verseLists[0].length}, DUE: ${verseLists[1].length}, KNOWN: ${verseLists[2].length}');
      
      final i =
      verseLists.indexWhere((it) => it.any((verse) => verse.id == path.id));
      if (i > -1) {
        box = VerseBox.values[i];
        verses = verseLists[i];
        _log.info('Found verse ${path.id} in box: $box');
      } else {
        _log.warning('Verse ${path.id} NOT FOUND in any box');
        _log.fine('NEW box IDs (first 5): ${verseLists[0].map((v) => v.id).take(5).toList()}');
        _log.fine('DUE box IDs (first 5): ${verseLists[1].map((v) => v.id).take(5).toList()}');
        _log.fine('KNOWN box IDs (first 5): ${verseLists[2].map((v) => v.id).take(5).toList()}');
      }
    } else {
      final it = await _orderedVerses(I<OrderedVersesAllBloc>());
      _log.fine('ALL verses count: ${it.length}');
      
      if (it.any((verse) => verse.id == path.id)) {
        box = VerseBox.ALL;
        verses = it;
        _log.info('Found verse ${path.id} in ALL verses');
      } else {
        _log.warning('Verse ${path.id} NOT FOUND in ALL verses');
        _log.fine('Sample ALL verse IDs (first 10): ${it.map((v) => v.id).take(10).toList()}');
      }
    }
    
    _log.info('Returning box: $box with ${verses.length} verses');
    return (box, [...verses]);
  }

  Future<List<Verse>> _orderedVerses(OrderedVersesBloc bloc) {
    return bloc.stream
        .startWith(bloc.state)
        .where((orderedState) =>
        [OrderSuccess, OrderFailure].contains(orderedState.runtimeType))
        .map((orderedState) =>
    orderedState is OrderSuccess ? orderedState.verses : <Verse>[])
        .first;
  }
}
