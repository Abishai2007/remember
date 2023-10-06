import 'dart:isolate';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:repository/repository.dart';

import '../blocs/current_account/current_account.dart';
import '../utils/verse_util.dart';

class VerseService {
  static VerseService? _instance;
  late final L10n _refL10n;
  late final CurrentAccount _account;

  factory VerseService() {
    final referenceLocale =
        TextUtil.appLocale(di.get<CurrentAccount>().langRef) ??
            L10n.current.locale;
    if (!TextUtil.localeEqual(_instance?._refL10n.locale, referenceLocale)) {
      _instance = VerseService._internal(referenceLocale);
    }
    return _instance!;
  }

  VerseService._internal(Locale referenceLocale) {
    _account = di.get<CurrentAccount>();
    _refL10n = L10n(referenceLocale);
    _refL10n
        .load()
        .then((value) => null, onError: (err) => debugPrint(err.toString()));
  }

  List<Verse> mapVersesToBoxAll(List<Verse> verses, VerseOrder order) {
    // move to service
    final result = verses.where((verse) {
      return true;
    }).toList();
    result.sort(VerseUtil.compare(order));
    return result;
  }

  List<Verse> mapVersesToBoxNew(List<Verse> verses, VerseOrder order) {
    final result = verses.where((verse) {
      return verse.due == null;
    }).toList();
    result.sort(VerseUtil.compare(order));
    return result;
  }

  List<Verse> mapVersesToBoxDue(List<Verse> verses, VerseOrder order) {
    final today = DateService().today;
    final result = verses.where((verse) {
      return verse.due != null && today >= verse.due!;
    }).toList();
    result.sort(VerseUtil.compare(order));
    return result;
  }

  List<Verse> mapVersesToBoxKnown(List<Verse> verses, VerseOrder order) {
    final today = DateService().today;
    final result = verses.where((verse) {
      return verse.due != null && verse.due! > today;
    }).toList();
    result.sort(VerseUtil.compare(order));
    return result;
  }

  Future<List<Verse>> fromEntities(Iterable<VerseEntity> entities) async {
    final books = _account.books;
    final reviewLimit = _account.reviewLimit;
    final reviewFrequency = _account.reviewFrequency;
    final deviceId = di.get<Settings>().deviceId;
    return Isolate.run(() => VerseUtil.fromEntities(
      entities,
      books: books,
      reviewLimit: reviewLimit,
      reviewFrequency: reviewFrequency,
      deviceId: deviceId,
    ));
  }

  Verse committed(Verse v) {
    final today = DateService().today;
    return v.copyWith(
        commit: today,
        due: VerseUtil.due(
          commit: today,
          reviewLimit: _account.reviewLimit,
          reviewFrequency: _account.reviewFrequency,
        ),
        level: 0,
        color: VerseUtil.color(0));
  }

  Verse forgotten(Verse v) {
    final today = DateService().today;
    return v.copyWith(
        review: today,
        due: VerseUtil.due(
            review: today,
            level: 0,
            reviewFrequency: _account.reviewFrequency,
            reviewLimit: _account.reviewLimit),
        level: 0,
        color: VerseUtil.color(0));
  }

  Verse remembered(Verse v) {
    final today = DateService().today;
    final limit = _account.reviewLimit;
    final offset = VerseUtil.dueOffset(
      v.level + 1,
      reviewFrequency: _account.reviewFrequency,
    );
    if (limit == 0 || limit >= offset) {
      return v.copyWith(
          review: today,
          due: today.addDays(offset),
          level: v.level + 1,
          color: VerseUtil.color(v.level + 1));
    } else {
      return v.copyWith(review: today, due: today.addDays(limit));
    }
  }

  Verse movedToNew(Verse v) {
    return v
        .copyWith(level: -1, nullValues: ['commit', 'review', 'due', 'color']);
  }

  Verse movedToDue(Verse v) {
    final today = DateService().today;
    if (v.review != null) {
      final level = v.level - 1;
      final review = today.subtractDays(VerseUtil.dueOffset(level,
          reviewFrequency: _account.reviewFrequency));
      return v.copyWith(
          review: review,
          due: VerseUtil.due(
              review: review,
              level: level,
              reviewLimit: _account.reviewLimit,
              reviewFrequency: _account.reviewFrequency),
          level: level,
          color: VerseUtil.color(level));
    } else if (v.commit != null) {
      return v.copyWith(
        commit: today,
        due: VerseUtil.due(
          commit: today,
          reviewLimit: _account.reviewLimit,
          reviewFrequency: _account.reviewFrequency,
        ),
      );
    } else {
      return v;
    }
  }

  Verse postponed(Verse v, int days) {
    if (v.review != null) {
      return v.copyWith(review: v.review!.addDays(days));
    } else if (v.commit != null) {
      return v.copyWith(commit: v.commit!.addDays(days));
    } else {
      return v;
    }
  }

  Verse addTag(Verse v, TagEntity tag) {
    final tags = Map<int, String?>.of(v.tags);
    tags[tag.id] = tag.text;
    return v.copyWith(
      tags: tags,
    );
  }

  Verse removeTag(Verse v, TagEntity tag) {
    final tags = Map<int, String?>.of(v.tags);
    tags.remove(tag.id);
    return v.copyWith(
      tags: tags,
    );
  }

  bool hasTag(Verse v, TagEntity tag) {
    return v.tags.containsKey(tag.id);
  }

  bool hasRange(String reference) {
    return reference.contains(RegExp(r'\d+\s*[:.,。：、．]\d+\s*[-〜一—][\d\s]*$'));
  }

  int last(String reference) {
    final pattern = RegExp(r'(?<=\d+\s*[-〜一—])\d+$');
    final match = pattern.firstMatch(reference);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  String? numberPart(String reference) {
    final pattern = RegExp(r'(?<!^)\d+.+$');
    final match = pattern.firstMatch(reference);
    return match?.group(0);
  }

  String spokenReference(String reference) {
    final _book = VerseUtil.book(reference, _account.books).spokenName;
    final _chapter = VerseUtil.chapter(reference);
    final _first = VerseUtil.first(reference);
    final _last = last(reference);
    return _book != null && _first > 0
        ? _last > 0
            ? '$_book $_chapter, ${_refL10n.t8('Verses.range', [
                    _first.toString(),
                    _last.toString()
                  ])}'
            : '$_book $_chapter, $_first'
        : reference;
  }

  String formattedReference(String reference) {
    final bookName = VerseUtil.book(reference, _account.books).name;
    final numbers = numberPart(reference);
    return bookName != null && numberPart != null
        ? '$bookName $numbers'
        : reference;
  }

  String spokenPassage(String passage, Locale locale) {
    if (locale.languageCode == 'zh') {
      return passage.replaceAll(
          RegExp(r'(?<![\u3000-\u303F]\s*)\s*\n+', unicode: true), '。\n');
    } else {
      return passage.replaceAll(
          RegExp(r'(?<!\p{P}\s*)\s*\n+', unicode: true), ';\n');
    }
  }

  List<String> lines(Verse verse, {referenceIncluded = true}) {
    var result = TextService().lines(verse.passage);
    if (referenceIncluded && _account.referenceIncluded) {
      result[result.length - 1] += '\n\n';
      result.add(verse.reference);
    }
    return result;
  }

  List<List<String>> words(Verse verse) {
    var result = TextService().words(verse.passage);
    if (_account.referenceIncluded) {
      result[result.length - 1][result[result.length - 1].length - 1] += '\n\n';
      result.add(TextService().splitReference(verse.reference));
    }
    return result;
  }

  String subject(Verse verse) {
    var subject = verse.reference;
    if (verse.topic != null && verse.topic!.isNotEmpty) {
      subject =
          '${VerseService().title(verse)} (${VerseService().subtitle(verse)})';
    }
    return subject;
  }

  String title(Verse verse) {
    return _account.topicPreferred ? verse.topic ?? '' : verse.reference;
  }

  String subtitle(Verse verse) {
    return _account.topicPreferred ? verse.reference : verse.topic ?? '';
  }
}
