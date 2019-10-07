import 'dart:async';
import 'dart:math';

import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/sample_data.dart';

import 'verse_list_bloc.dart';

/// Business logic for overview and flashcard page
class OverviewBloc extends VerseListBloc {
  VerseRepository repository;

  OverviewBloc(this.repository, PreferenceBloc prefs) : super(prefs) {
    flashcardMode = FlashcardMode.SINGLE;
    setPosition(0);
    if (repository != null) {
      setTab(ListTab.NEW);
      repository.isEmpty().then(addSampleData).then((_) => fetchVerses()); // for development only
      // fetchVerses();  // for production
    }
  }

  @override
  dispose() {
    super.dispose();
  }


  // STREAMS

  @override
  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    int collectionId = await prefs.getInt('prefCurrentCollection');
    List<Verse> verses = await repository.filter(collectionId, query: query);
    setVerses(verses);
  }

  Function(Verse) get updateVerse => repository.update;

  Function(int) get deleteVerseById => repository.delete;


  // EVENTS

  @override
  Future<int> remember(Verse verse) {
    print('remember verse ${verse.reference}');

    // todo: check preferences for review limit, review frequency
    final DateTime now = DateTime.now();
    int limit = MAX_INT;
    double frequency = 2.0;
    int offset = min(limit, pow(frequency, verse.level).round() * MS_PER_DAY);
    verse.reviewedOn = now;
    verse.dueOn = DateTime.fromMillisecondsSinceEpoch(
        now.millisecondsSinceEpoch + offset);
    verse.level++;
    return repository.update(verse);
  }

  @override
  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    final DateTime now = DateTime.now();
    verse.reviewedOn = now;
    verse.dueOn = now;
    verse.level = 0;
    return repository.update(verse);
  }


  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    verse.dueOn = verse.committedOn;
    verse.level = 0;
    return repository.update(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.dueOn = DateTime.now();
    return repository.update(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    verse.dueOn = null;
    verse.reviewedOn = null;
    verse.level = null;
    return repository.update(verse);
  }


}
