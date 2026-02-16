import 'dart:async';
import 'dart:math';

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

  // Configurable delay for testing
  Duration _blocSyncDelay = Duration(milliseconds: 20);
  
  /// Set delay for testing
  void setBlocSyncDelay(Duration delay) {
    _blocSyncDelay = delay;
  }

  /// Resolves verses and starting index from selection and batch size.
  static (List<Verse>, int) resolveVersesAndIndex(
    List<Verse> allVerses,
    Map<int, Verse> selection,
    int batchSize,
  ) {
    List<Verse> verses = [...allVerses];
    int index = 0;
    if (selection.length == 1) {
      index = verses.indexWhere((v) => selection.containsKey(v.id));
      if (index < 0) index = 0;
    } else if (selection.length > 1) {
      verses = allVerses.where((v) => selection.containsKey(v.id)).toList();
    }
    if (selection.length <= 1) {
      (verses, index) = batchWindow(verses, index, batchSize);
    }
    return (verses, index);
  }

  static final _random = Random();

  /// Returns [count] random elements from [source] using partial Fisher-Yates.
  /// O(count) instead of O(n) for a full shuffle.
  static List<Verse> randomSample(List<Verse> source, int count) {
    final list = [...source];
    final n = list.length;
    final k = count.clamp(0, n);
    for (int i = 0; i < k; i++) {
      final j = i + _random.nextInt(n - i);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list.sublist(0, k);
  }

  /// Pure batch windowing: selects a window of [batchSize] around [index].
  static (List<Verse>, int) batchWindow(List<Verse> verses, int index, int batchSize) {
    if (verses.isEmpty) return (verses, 0);
    index = index.clamp(0, verses.length - 1);
    if (batchSize > 0 && batchSize < verses.length) {
      int start = index;
      if (start + batchSize > verses.length) {
        start = verses.length - batchSize;
      }
      return (verses.sublist(start, start + batchSize), index - start);
    }
    return (verses, index);
  }

  /// Returns the number of companion verses for inverse (KNOWN box) review.
  static int inverseCompanionCount(int batchSize, int poolSize) {
    return batchSize > 0 ? batchSize - 1 : poolSize;
  }

  Future<FlashcardLoaded> toFlashcardLoaded(HomeFlashcardPath path) async {
    var (box, verses) = await findBoxOfVerse(path);
    var index = verses.indexWhere((verse) => verse.id == path.id);
    if (index < 0) return FlashcardLoaded(verses: verses, box: null, index: 0, inverse: false);
    if (box == VerseBox.KNOWN) {
      final verse = verses.removeAt(index);
      final batchSize = I<CurrentAccount>().inverseLimit;
      final companionCount = inverseCompanionCount(batchSize, verses.length);
      verses = randomSample(verses, companionCount);
      verses.insert(0, verse);
      index = 0;
    } else if (box == VerseBox.DUE) {
      final batchSize = I<CurrentAccount>().reviewBatch;
      (verses, index) = batchWindow(verses, index, batchSize);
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
    // Wait for BLoC state synchronization after date changes
    await Future.delayed(_blocSyncDelay);
    
    VerseBox? box;
    List<Verse> verses = [];

    _log.info('Looking for verse ID ${path.id}');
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
        .where((orderedState) {
          return [OrderSuccess, OrderFailure].contains(orderedState.runtimeType) &&
              (orderedState is! OrderSuccess || !orderedState.isUpdating);
        })
        .map((orderedState) =>
    orderedState is OrderSuccess ? orderedState.verses : <Verse>[])
        .first
        .timeout(Duration(seconds: 10), onTimeout: () {
      _log.warning('Timeout waiting for OrderedVersesBloc to finish updating');
      final currentState = bloc.state;
      return currentState is OrderSuccess ? currentState.verses : <Verse>[];
    });
  }
}
