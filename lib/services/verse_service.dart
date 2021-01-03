import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/utils/color.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

class VerseService {
  static final VerseService _instance = VerseService._internal();

  factory VerseService() {
    return _instance;
  }

  VerseService._internal();

  List<Verse> mapVersesToBoxAll(List<Verse> verses, VerseOrder order) {
    // move to service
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
      return verse.due != null && verse.due <= today;
    }).toList();
    result.sort(compare(order));
    return result;
  }

  List<Verse> mapVersesToBoxKnown(List<Verse> verses, VerseOrder order) {
    final today = LocalDate.today();
    final result = verses.where((verse) {
      return verse.due != null && verse.due > today;
    }).toList();
    result.sort(compare(order));
    return result;
  }

  static int Function(Verse, Verse) compare(VerseOrder order) {
    // move to service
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

  Color color(int level) {
    return level < 0
        ? Colors.transparent
        : FlatDark.wheel[level % Flat.wheel.length];
  }

  LocalDate due({LocalDate commit, LocalDate review, int level}) {
    if (review != null && level > -1) {
      return review.addDays(_dueOffset(level));
    } else {
      return commit;
    }
  }

  int _dueOffset(int level) {
    return level > 0 ? pow(2, level - 1) : 0;
  }

  Verse committed(Verse v) {
    return v.copyWith(
        commit: LocalDate.today(),
        due: due(commit: LocalDate.today()),
        level: 0,
        color: color(0));
  }

  Verse forgotten(Verse v) {
    return v.copyWith(
        review: LocalDate.today(),
        due: due(review: LocalDate.today(), level: 0),
        level: 0,
        color: color(0));
  }

  Verse remembered(Verse v) {
    final level = v.level + 1;
    return v.copyWith(
        review: LocalDate.today(),
        due: due(review: LocalDate.today(), level: level),
        level: level,
        color: color(level));
  }

  Verse movedToNew(Verse v) {
    return v
        .copyWith(level: -1, nullValues: ['commit', 'review', 'due', 'color']);
  }

  Verse movedToDue(Verse v) {
    assert(v.review != null && v.level > 0);
    final level = v.level - 1;
    final review = LocalDate.today().subtractDays(_dueOffset(level));
    return v.copyWith(
        review: LocalDate.today().subtractDays(_dueOffset(level)),
        due: due(review: review, level: level),
        level: level,
        color: color(level));
  }

  Verse addTag(Verse v, TagEntity tag) {
    final tags = Map<int, String>.of(v.tags);
    tags[tag.id] = tag.text;
    return v.copyWith(tags: tags);
  }

  Verse removeTag(Verse v, TagEntity tag) {
    final tags = Map<int, String>.of(v.tags);
    tags.remove(tag.id);
    return v.copyWith(tags: tags);
  }

  bool hasTag(Verse v, TagEntity tag) {
    return v.tags.containsKey(tag.id);
  }

  int countWords(Verse v, String language) {
    if (language.startsWith(RegExp(r'zh'))) {
      return 0; // todo: implement Chinese, Korean, Hebrew, Arabic...
    } else {
      return v.passage.split(RegExp(r'\s+')).length;
    }
  }

  List<String> lines(Verse v) {
    return v.passage.split(RegExp(r'\n+'));
  }
}
