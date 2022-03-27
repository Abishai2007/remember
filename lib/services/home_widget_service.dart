import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';

import '../models/models.dart';
import 'account_service.dart';

class HomeWidgetService {
  static final HomeWidgetService _instance = HomeWidgetService._internal();

  factory HomeWidgetService() {
    return _instance;
  }

  HomeWidgetService._internal();

  Future<bool> updateStackWidgetInBackground() async {
    await AccountService().init();
    final entities = await VersesRepositoryHive()
        .readList(accountId: AccountService().accountId, deleted: false);
    return updateStackWidget(entities);
  }

  Future<bool> updateStackWidget(List<VerseEntity> entities) {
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

  /// Called when Doing Background Work initiated from Widget
  static void backgroundCallback(Uri? data) async {
    print(data);

    if (data!.host == 'titleclicked') {
      final greetings = [
        'Hello',
        'Hallo',
        'Bonjour',
        'Hola',
        'Ciao',
        '哈洛',
        '안녕하세요',
        'xin chào'
      ];
      final selectedGreeting = greetings[Random().nextInt(greetings.length)];
      await HomeWidget.saveWidgetData<String>('title', selectedGreeting);
      await HomeWidget.updateWidget(
          name: 'HomeWidgetExampleProvider', iOSName: 'HomeWidgetExample');
    }
  }

  Future<List<bool?>> _sendData() async {
    try {
      return Future.wait([
        HomeWidget.saveWidgetData<String>('title', 'reference'),
        HomeWidget.saveWidgetData<String>('message', 'topic'),
      ]);
    } on PlatformException catch (exception) {
      debugPrint('Error Sending Data. $exception');
      return [];
    }
  }

  Future<bool?> _updateWidget() async {
    try {
      return HomeWidget.updateWidget(
          name: 'StackWidgetProvider', iOSName: 'StackWidgetProvider');
    } on PlatformException catch (exception) {
      debugPrint('Error Updating Widget. $exception');
    }
  }

  Future<dynamic> _loadData() async {
    try {
      return Future.wait([
        HomeWidget.getWidgetData<String>('title', defaultValue: 'Default Title')
            .then((value) => debugPrint('from widget $value')),
        HomeWidget.getWidgetData<String>('message',
                defaultValue: 'Default Message')
            .then((value) => debugPrint('from widget $value')),
      ]);
    } on PlatformException catch (exception) {
      debugPrint('Error Getting Data. $exception');
      return [];
    }
  }

  Future<void> _sendAndUpdate() async {
    await _sendData();
    await _updateWidget();
  }

  void checkForWidgetLaunch() {
    HomeWidget.initiallyLaunchedFromHomeWidget().then(launchedFromWidget);
  }

  void launchedFromWidget(Uri? uri) {
    print('launchedFromWidget');
    if (uri != null) {
      int id = uri.port;
      Box box =
          Box.values.firstWhere((box) => box.name == uri.host.toUpperCase());
      print('Home widget verse clicked: $box/$id');
    }
  }

  void startBackgroundUpdate() {
    Workmanager().registerPeriodicTask('1', 'widgetBackgroundUpdate',
        frequency: Duration(minutes: 15),
        initialDelay: Duration(seconds: 5),
        existingWorkPolicy: ExistingWorkPolicy.replace);
  }

  void _stopBackgroundUpdate() {
    Workmanager().cancelByUniqueName('1');
  }
}
