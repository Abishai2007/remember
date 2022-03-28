import 'dart:convert';

import 'package:home_widget/home_widget.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

import '../models/models.dart';
import 'account_service.dart';

class HomeWidgetService {
  static final HomeWidgetService _instance = HomeWidgetService._internal();

  factory HomeWidgetService() {
    return _instance;
  }

  HomeWidgetService._internal();

  Future<bool> updateStackWidget(List<VerseEntity> entities) {
    print('HomeWidgetService.updateStackWidget(${entities.length} entities))');
    final allVerses = VerseService().fromEntities(entities);
    var verses =
        VerseService().mapVersesToBoxDue(allVerses, AccountService().orderDue);
    var box = Box.DUE;
    if (verses.length == 0) {
      verses = VerseService()
          .mapVersesToBoxKnown(allVerses, AccountService().orderKnown);
      box = Box.KNOWN;
    }
    if (verses.length == 0) {
      verses = VerseService()
          .mapVersesToBoxNew(allVerses, AccountService().orderNew);
      box = Box.NEW;
    }
    return Future.wait<bool?>([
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
