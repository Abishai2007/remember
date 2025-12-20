import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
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
        .debounceTime(const Duration(milliseconds: 500))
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

    // Get sample text from BIBLE_DEFAULTS for the account language
    final languageCode = account.language.toString();
    final config = BIBLE_DEFAULTS[languageCode] ??
                   BIBLE_DEFAULTS[account.language.languageCode];
    final emptyMessage = config?.sample ?? BIBLE_DEFAULTS['en']!.sample;

    // Store widget data for background updates
    await _storeWidgetData(
      allVerses,
      orderDue: account.orderDue,
      orderKnown: account.orderKnown,
      orderNew: account.orderNew,
      topicPreferred: account.topicPreferred,
      emptyMessage: emptyMessage,
    );

    return _updateStackWidget(
      allVerses,
      orderDue: account.orderDue,
      orderKnown: account.orderKnown,
      orderNew: account.orderNew,
      topicPreferred: account.topicPreferred,
      emptyMessage: emptyMessage,
      account: account,
    );
  }


  Future<bool> _updateStackWidget(
    List<Verse> allVerses, {
    required VerseOrder orderDue,
    required VerseOrder orderKnown,
    required VerseOrder orderNew,
    required bool topicPreferred,
    required String emptyMessage,
    required CurrentAccount account,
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
      
      // Limit to 12 verses for widget performance
      if (verses.length > 12) {
        verses = verses.take(12).toList();
        _log.fine('Limited to ${verses.length} verses for widget performance');
      }
      
      // Prepare JSON for isolate with timeout protection
      final versesJson = verses.map((entity) => entity.toJson()).toList();
      
      // Efficiently truncate passages and strip markup in a single compute operation
      final processedVerses = await compute(VerseUtil.prepareVersesForWidget, versesJson)
          .timeout(const Duration(seconds: 5), onTimeout: () {
        _log.warning('Verse processing timed out, using original data');
        return versesJson;
      });
      
      _log.fine('Processed ${processedVerses.length} verses for widget (truncated to 500 chars and stripped markup)');
      
      // Update widget data with individual error handling
      // Save both verse data AND account settings to native storage
      final results = await Future.wait<bool?>([
        _safeWidgetDataSave('topicPreferred', topicPreferred),
        _safeWidgetDataSave('box', box.name),
        _safeWidgetDataSave('empty', emptyMessage),
        _safeWidgetDataSave('verses', jsonEncode(processedVerses)),
        // Account settings for background widget task
        _safeWidgetDataSave('reviewFrequency', account.reviewFrequency),
        _safeWidgetDataSave('dailyGoal', account.dailyGoal),
        _safeWidgetDataSave('reviewLimit', account.reviewLimit),
        _safeWidgetDataSave('language', account.language.toString()),
        _safeWidgetDataSave('accountId', account.id),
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

  /// Update widget from stored data (used by background task)
  Future<bool> updateFromStorage() async {
    _log.fine('$runtimeType.updateFromStorage()');
    final box = await Hive.openBox(_storageName);
    final lastDate = box.get('date') as LocalDate?;
    final today = DateService().today;
    
    if (lastDate == null || lastDate < today) {
      _log.fine('Updating widget from storage - lastDate ($lastDate) < today ($today)');
      await box.put('date', today);
      
      final verses = (box.get('verses') ?? []).cast<Verse>();
      final orderDue = box.get('orderDue') as VerseOrder? ?? VerseOrder.DATE;
      final orderKnown = box.get('orderKnown') as VerseOrder? ?? VerseOrder.DATE;
      final orderNew = box.get('orderNew') as VerseOrder? ?? VerseOrder.DATE;
      final topicPreferred = box.get('topicPreferred') as bool? ?? false;
      final emptyMessage = box.get('emptyMessage') as String? ?? '';
      
      // For background updates, use the current account from DI if available
      // This will work in the background isolate since we initialize DI
      CurrentAccount currentAccount;
      try {
        currentAccount = I<CurrentAccount>();
      } catch (e) {
        _log.warning('CurrentAccount not available in background, creating default: $e');
        currentAccount = CurrentAccount();
      }
      
      return _updateStackWidget(
        verses,
        orderDue: orderDue,
        orderKnown: orderKnown,
        orderNew: orderNew,
        topicPreferred: topicPreferred,
        emptyMessage: emptyMessage,
        account: currentAccount,
      );
    } else {
      _log.fine('Widget already updated today');
      return true;
    }
  }

  /// Store widget data for background updates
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
    
    // Get current account for background storage
    final account = I<CurrentAccount>();
    
    await Future.wait<void>([
      box.put('date', DateService().today),
      box.put('verses', allVerses),
      box.put('orderDue', orderDue),
      box.put('orderKnown', orderKnown),
      box.put('orderNew', orderNew),
      box.put('topicPreferred', topicPreferred),
      box.put('emptyMessage', emptyMessage),
      // Store account info for background context
      box.put('accountId', account.id),
      box.put('reviewFrequency', account.reviewFrequency),
      box.put('dailyGoal', account.dailyGoal),
      box.put('reviewLimit', account.reviewLimit),
      box.put('language', account.language.toString()),
    ]);
  }

}
