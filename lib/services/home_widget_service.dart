import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:remem_me/services/verse_service.dart';

import '../blocs/current_account/current_account.dart';
import '../models/models.dart';

class HomeWidgetService {
  static final HomeWidgetService _instance = HomeWidgetService._internal();

  factory HomeWidgetService() {
    return _instance;
  }

  HomeWidgetService._internal();

  Future<bool> updateStackWidget(List<Verse> entities) {
    debugPrint('HomeWidgetService.updateStackWidget(${entities.length} entities))');
    final account = inject.get<CurrentAccount>();
    final allVerses = VerseService().fromEntities(entities);
    var verses =
        VerseService().mapVersesToBoxDue(allVerses, account.orderDue);
    var box = Box.DUE;
    if (verses.isEmpty) {
      verses = VerseService()
          .mapVersesToBoxKnown(allVerses, account.orderKnown);
      box = Box.KNOWN;
    }
    if (verses.isEmpty) {
      verses = VerseService()
          .mapVersesToBoxNew(allVerses, account.orderNew);
      box = Box.NEW;
    }
    return Future.wait<bool?>([
      HomeWidget.saveWidgetData('topicPreferred', account.topicPreferred),
      HomeWidget.saveWidgetData('box', box.name),
      HomeWidget.saveWidgetData(
          'empty', L10n.current.t8('Verse.passage.default')),
      HomeWidget.saveWidgetData(
        'verses',
        jsonEncode(verses.map((entity) => entity.toJson()).toList()),
      ),
      HomeWidget.updateWidget(
        name: 'StackWidgetProvider',
        iOSName: 'StackWidget',
      ),
    ]).then((value) {
      return !value.contains(false);
    });
  }
}
