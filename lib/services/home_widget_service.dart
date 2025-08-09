import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart' show LocalDate, I, L10n, DateService;
import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../util/verse_util.dart';

class HomeWidgetService {
  static final _log = Logger('HomeWidgetService');
  static const _storageName = 'homeWidget';
  static final HomeWidgetService _instance = HomeWidgetService._internal();

  // Stream for debouncing widget updates
  final _updateController = StreamController<List<Verse>>.broadcast();
  late final StreamSubscription _updateSubscription;

  factory HomeWidgetService() {
    return _instance;
  }

  HomeWidgetService._internal() {
    // Set up debounced stream processing similar to FilteredVersesBloc
    _updateSubscription = _updateController.stream
        .debounceTime(const Duration(seconds: 5))
        .listen((verses) {
      _performUpdate(verses);
    });
  }

  Future<bool> update(List<Verse> verses) async {
    _log.fine('$runtimeType.update(${verses.length} verses) - queuing for debounced update');
    // Queue the update for debounced processing
    _updateController.add(verses);
    return true; // Return immediately, actual update happens after debounce
  }

  Future<bool> _performUpdate(List<Verse> verses) async {
    _log.fine('$runtimeType._performUpdate(${verses.length} verses)');
    final account = I<CurrentAccount>();
    final allVerses = await VerseService().fromEntities(verses);
    _storeWidgetData(
      allVerses,
      orderDue: account.orderDue,
      orderKnown: account.orderKnown,
      orderNew: account.orderNew,
      topicPreferred: account.topicPreferred,
      emptyMessage: L10n.current.t8('Verse.passage.default'),
    );
    return _updateStackWidget(
      allVerses,
      orderDue: account.orderDue,
      orderKnown: account.orderKnown,
      orderNew: account.orderNew,
      topicPreferred: account.topicPreferred,
      emptyMessage: L10n.current.t8('Verse.passage.default'),
    );
  }

  Future<bool> updateFromStorage() async {
    _log.fine('$runtimeType.updateFromStorage()');
    final box = await Hive.openBox(_storageName);
    final lastDate = box.get('date') as LocalDate;
    final today = DateService().today;
    _log.fine('lastDate ($lastDate) < today ($today): ${lastDate < today}');
    if (lastDate < today) {
      box.put('date', today);
      return _updateStackWidget(
        (box.get('verses') ?? []).cast<Verse>(),
        orderDue: box.get('orderDue') as VerseOrder,
        orderKnown: box.get('orderKnown') as VerseOrder,
        orderNew: box.get('orderNew') as VerseOrder,
        topicPreferred: box.get('topicPreferred') as bool,
        emptyMessage: box.get('emptyMessage') as String,
      );
    } else {
      return true;
    }
  }

  Future<bool> _updateStackWidget(
    List<Verse> allVerses, {
    required VerseOrder orderDue,
    required VerseOrder orderKnown,
    required VerseOrder orderNew,
    required bool topicPreferred,
    required String emptyMessage,
  }) async {
    try {
      _log.fine('$runtimeType._updateStackWidget(${allVerses.length} verses)');
      
      var verses = VerseUtil.mapVersesToBoxDue((verses: allVerses, order: orderDue, today: DateService().today));
      var box = VerseBox.DUE;
      if (verses.isEmpty) {
        verses = VerseUtil.mapVersesToBoxKnown((verses: allVerses, order: orderKnown, today: DateService().today));
        box = VerseBox.KNOWN;
      }
      if (verses.isEmpty) {
        verses = VerseUtil.mapVersesToBoxNew((verses: allVerses, order: orderNew));
        box = VerseBox.NEW;
      }
      
      _log.fine('Selected ${verses.length} verses from box ${box.name} for widget');
      
      // Prepare JSON for isolate with timeout protection
      final versesJson = verses.map((entity) => entity.toJson()).toList();
      
      // Strip formatting from passages in an isolate with timeout
      final strippedVerses = await compute(VerseUtil.stripVersesMarkup, versesJson)
          .timeout(const Duration(seconds: 10), onTimeout: () {
        _log.warning('Verse markup stripping timed out, using original data');
        return versesJson;
      });
      
      _log.fine('Processed ${strippedVerses.length} verses for widget');
      
      // Update widget data with individual error handling
      final results = await Future.wait<bool?>([
        _safeWidgetDataSave('topicPreferred', topicPreferred),
        _safeWidgetDataSave('box', box.name),
        _safeWidgetDataSave('empty', emptyMessage),
        _safeWidgetDataSave('verses', jsonEncode(strippedVerses)),
        _safeWidgetUpdate(),
      ]);
      
      final success = !results.contains(false);
      _log.fine('Widget update completed with success: $success');
      return success;
      
    } catch (e, stackTrace) {
      _log.severe('Critical error in _updateStackWidget: $e');
      _log.severe('Stack trace: $stackTrace');
      return false;
    }
  }
  
  /// Safely save widget data with error handling
  Future<bool> _safeWidgetDataSave(String key, dynamic value) async {
    try {
      return await HomeWidget.saveWidgetData(key, value) ?? false;
    } catch (e) {
      _log.warning('Failed to save widget data for key $key: $e');
      return false;
    }
  }
  
  /// Safely update widget with error handling
  Future<bool> _safeWidgetUpdate() async {
    try {
      return await HomeWidget.updateWidget(
        name: 'StackWidgetProvider',
        androidName: 'StackWidgetProvider',
        iOSName: 'StackWidget',
        qualifiedAndroidName: 'me.remem.app.StackWidgetProvider',
      ) ?? false;
    } catch (e) {
      _log.severe('Failed to update widget: $e');
      return false;
    }
  }
  
  /// Dispose of resources when service is no longer needed
  /// Note: As a singleton, this is primarily for tests and hot reloads
  void dispose() {
    _updateSubscription.cancel();
    _updateController.close();
    _log.fine('HomeWidgetService disposed');
  }

  Future<void> _storeWidgetData(
    List<Verse> allVerses, {
    required VerseOrder orderDue,
    required VerseOrder orderKnown,
    required VerseOrder orderNew,
    required bool topicPreferred,
    required String emptyMessage,
  }) async {
    _log.fine('HomeWidgetService._storeWidgetData(${allVerses.length} verses)');
    final box = await Hive.openBox(_storageName);
    await Future.wait<void>([
      box.put('date', DateService().today),
      box.put('verses', allVerses),
      box.put('orderDue', orderDue),
      box.put('orderKnown', orderKnown),
      box.put('orderNew', orderNew),
      box.put('topicPreferred', topicPreferred),
      box.put('emptyMessage', emptyMessage),
    ]);
  }

  // Clean up resources
  void dispose() {
    _updateSubscription.cancel();
    _updateController.close();
  }
}
