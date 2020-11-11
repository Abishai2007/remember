import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';


class VerseService {
  static final VerseService _instance = VerseService._internal();

  factory VerseService() {
    return _instance;
  }

  VerseService._internal();



  List<Verse> mapVersesToBoxAll(List<Verse> verses, VerseOrder order) {  // move to service
    final result = verses.where((verse) {
      return true;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  List<Verse> mapVersesToBoxNew(List<Verse> verses, VerseOrder order) {
    final result = verses.where((verse) {
      return verse.due == null;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  List<Verse> mapVersesToBoxDue(List<Verse> verses, VerseOrder order) {
    final today = LocalDate.today();
    final result = verses.where((verse) {
      return verse.due != null && verse.due > today;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  List<Verse> mapVersesToBoxKnown(List<Verse> verses, VerseOrder order) {
    final today = LocalDate.today();
    final result = verses.where((verse) {
      return verse.due != null && verse.due <= today;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  static int Function(Verse, Verse) compare(VerseOrder order) {  // move to service
    switch (order) {
      case VerseOrder.ALPHABET:
        return (a, b) => a.reference.compareTo(b.reference);
      case VerseOrder.BIBLE:
        return (a, b) => a.passage.compareTo(b.passage);
      case VerseOrder.TOPIC:
      // TODO: Handle this case.
        break;
      case VerseOrder.DATE:
      // TODO: Handle this case.
        break;
      case VerseOrder.PROGRESS:
      // TODO: Handle this case.
        break;
      case VerseOrder.RANDOM:
      // TODO: Handle this case.
        break;
    }
  }

  int numActive(List<Verse> verses) {
    return verses.where((verse) => !verse.due).toList().length;
  }

  int numDue(List<Verse> verses) {
    return verses.where((verse) => verse.due).toList().length;
  }

  Color color(int level) {
    return level == null
        ? Colors.transparent
        : Colors.primaries[(3 - level) % (Colors.primaries.length - 2)][900];
    // all colours except brown and blue grey
  }

  Verse committed(Verse v) {
    return v.copyWith(
        commit: LocalDate.today(),
        level: 0);
  }

/*

  Verse remember(Verse v) {
    final DateTime now = DateTime.now();
    int limit = MAX_INT;
    double frequency = 2.0;
    int offset = min(limit, pow(frequency, v.level).round() * MS_PER_DAY);
    return v.copyWith(
        recalledOn: DateUtil.format(now),
        dueOn: DateUtil.format(DateTime.fromMillisecondsSinceEpoch(
            now.millisecondsSinceEpoch + offset)),
        level: v.level + 1);
  }

  Verse restart(Verse v) {
    final DateTime now = DateTime.now();
    return v.copyWith(dueOn: DateUtil.format(now), level: 0);
  }

  Verse commit(Verse v) {
    final DateTime now = DateTime.now();
    return v.copyWith(
        dueOn: DateUtil.format(now),
        committedOn: DateUtil.format(now),
        level: 0);
  }

  Verse moveToDue(Verse v) {
    return v.copyWith(dueOn: DateUtil.format(DateTime.now()));
  }

  Verse moveToNew(Verse v) {
    return Verse(
        id: v.id,
        modified: v.modified,
        deleted: v.deleted,
        reference: v.reference,
        source: v.source,
        topic: v.topic,
        passage: v.passage,
        deckId: v.deckId,
        committedOn: null,
        dueOn: null,
        level: null);
  }

  bool isRecalledToday(Verse v) {
    return v.recalledOn != null &&
        DateUtil.parse(v.recalledOn).isAtSameMomentAs(DateUtil.today());
  }



*/



}