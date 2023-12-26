import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:hive/hive.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:time_machine/time_machine.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../utils/verse_util.dart';

class HomeWidgetService {
  static final _log = Logger('HomeWidgetService');
  static const _storageName = 'homeWidget';
  static final HomeWidgetService _instance = HomeWidgetService._internal();

  factory HomeWidgetService() {
    return _instance;
  }

  HomeWidgetService._internal();

  Future<void> launchedFromWidget(Uri? uri) async {
    _log.fine('HomeWidgetService.launchedFromWidget()');
    _log.fine('uri: $uri');
    if (uri != null) {
      int id = int.parse(uri.pathSegments.last);
      VerseBox box = VerseBox.values
          .firstWhere((box) => box.name == uri.host.toUpperCase());
      final orderBloc = OrderedVersesBloc.from(TabState(true, box));
      final orderState = await orderBloc.stream
          .startWith(orderBloc.state)
          .firstWhere(orderBloc.completed);
      if (orderState is OrderSuccess &&
          orderState.verses.any((verse) => verse.id == id)) {
        di<TabBloc>().add(TabUpdated(box, isLaunched: true));
        di<NavigationCubit>().go(HomePath(box,
            id: id,
            reviewMode: box == VerseBox.KNOWN
                ? orderState.order == VerseOrder.RANDOM
                    ? ReviewMode.random
                    : ReviewMode.inverse
                : ReviewMode.review));
      }
    }
  }

  Future<bool> update(List<Verse> verses) async {
    _log.fine('$runtimeType.update(${verses.length} verses)');
    final account = di<CurrentAccount>();
    final allVerses = await VerseService().fromEntities(verses);
    _storeWidgetData(
      allVerses,
      orderDue: account.orderDue,
      orderKnown: account.orderKnown,
      orderNew: account.orderNew,
      topicPreferred: account.topicPreferred,
      emptyMessage: L10n.current.t8('Verse.passage.default'),
    );
    return _upateStackWidget(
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
      return _upateStackWidget(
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

  Future<bool> _upateStackWidget(
    List<Verse> allVerses, {
    required VerseOrder orderDue,
    required VerseOrder orderKnown,
    required VerseOrder orderNew,
    required bool topicPreferred,
    required String emptyMessage,
  }) {
    _log.fine('$runtimeType._upateStackWidget(${allVerses.length} verses)');
    var verses = VerseUtil.mapVersesToBoxDue(allVerses, orderDue);
    var box = VerseBox.DUE;
    if (verses.isEmpty) {
      verses = VerseUtil.mapVersesToBoxKnown(allVerses, orderKnown);
      box = VerseBox.KNOWN;
    }
    if (verses.isEmpty) {
      verses = VerseUtil.mapVersesToBoxNew(allVerses, orderNew);
      box = VerseBox.NEW;
    }
    return Future.wait<bool?>([
      HomeWidget.saveWidgetData('topicPreferred', topicPreferred),
      HomeWidget.saveWidgetData('box', box.name),
      HomeWidget.saveWidgetData('empty', emptyMessage),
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
}
