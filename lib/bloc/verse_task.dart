import 'dart:math';

import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';

class VerseTask {
  static Verse recall(Verse v) {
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

  static Verse restart(Verse v) {
    final DateTime now = DateTime.now();
    return v.copyWith(dueOn: DateUtil.format(now), level: 0);
  }

  static Verse commit(Verse v) {
    final DateTime now = DateTime.now();
    return v.copyWith(
        dueOn: DateUtil.format(now),
        committedOn: DateUtil.format(now),
        level: 0);
  }

  static Verse moveToDue(Verse v) {
    return v.copyWith(dueOn: DateUtil.format(DateTime.now()));
  }

  static Verse moveToNew(Verse v) {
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

  static bool isRecalledToday(Verse v) {
    return v.recalledOn != null &&
        DateUtil.parse(v.recalledOn).isAtSameMomentAs(DateUtil.today());
  }
}