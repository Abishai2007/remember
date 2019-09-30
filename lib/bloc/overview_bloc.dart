import 'dart:async';
import 'dart:math';

import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/const.dart';
import 'package:remem_me/util/date.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import 'bloc_provider.dart';

enum ListTab { NEW, DUE, KNOWN, ALL }
enum FlashcardMode { SINGLE, FLIP }

/// Business logic for overview and flashcard page
class OverviewBloc extends BlocBase {
  final _verseController = BehaviorSubject<List<Verse>>();
  final _tabController = BehaviorSubject<ListTab>();
  final _positionController = BehaviorSubject<int>();
  FlashcardMode flashcardMode = FlashcardMode.SINGLE;
  VerseRepository _verseRepository;

  // final _visibleTabs = [ListTab.NEW, ListTab.KNOWN, ListTab.DUE];
  // todo: add listener to update the _visibleTabs when tab preference changes

  OverviewBloc(VerseRepository repository) {
    setPosition(0);
    if (repository != null) {
      setTab(ListTab.NEW);
      _verseRepository = repository;
      _verseRepository.isEmpty().then(_addSampleData); // for development only
      // fetchVerses();  // for production
    }
  }

  @override
  dispose() {
    _verseController.close();
    _tabController.close();
    _positionController.close();
  }

  List<Verse> _filter(List<Verse> verses, ListTab tab) {
    return verses.where((Verse verse) {
      switch (tab) {
        case ListTab.NEW:
          return verse.dueOn == null;
        case ListTab.DUE:
          return verse.dueOn != null && !FromToday.isFuture(verse.dueOn);
        case ListTab.KNOWN:
          return verse.dueOn != null && FromToday.isFuture(verse.dueOn);
        default:
          return true;
      }
    }).toList();
  }

  // STREAMS

  Observable<int> get position$ => _positionController.stream;

  // _positionController.stream.startWith(0) would create new observable instance
  // -> initialize streams in constructor

  Observable<ListTab> get tab$ => _tabController.stream;

  Observable<List<Verse>> get _listAll$ => _verseController.stream;

  Observable<List<Verse>> get currentList$ => tab$.switchMap((tab) {
        print('Tab Event received $tab');
        return _listAll$.map((List<Verse> verses) => _filter(verses, tab));
      });

  Observable<List<Verse>> list$(ListTab tab) =>
      _listAll$.map((List<Verse> verses) => _filter(verses, tab));

  Observable<Map<ListTab, int>> get count$ => Observable.combineLatest4(
      list$(ListTab.NEW),
      list$(ListTab.DUE),
      list$(ListTab.KNOWN),
      list$(ListTab.ALL),
      (n, d, k, a) => {
            ListTab.NEW: n.length as int,
            ListTab.DUE: d.length as int,
            ListTab.KNOWN: k.length as int,
            ListTab.ALL: a.length as int
          });

  /// the current verse and its position in the current list
  Observable<Tuple4<Verse, int, ListTab, bool>> get currentVerse$ =>
      Observable.combineLatest3(currentList$, position$, tab$,
          (List<Verse> list, int pos, ListTab tab) {
        return Tuple4<Verse, int, ListTab, bool>(
            list[pos], pos, tab, isLast(pos, list.length));
      });

  bool isLast(pos, length) => pos + 1 == length;

  // SINKS

  Future<void> fetchVerses({String query}) async {
    List<Verse> verses = await _verseRepository.filter(query: query);
    setVerses(verses);
  }

  Function(List<Verse>) get setVerses => _verseController.sink.add;

  Function(int) get setPosition => _positionController.sink.add;

  Function(ListTab) get setTab => _tabController.sink.add;

  Function(Verse) get updateVerse => _verseRepository.update;

  Function(int) get deleteVerseById => _verseRepository.delete;

  void nextPosition() {
    var nextPos = ++_positionController.value % _verseController.value.length;
    print('Next position: $nextPos');
    _positionController.sink.add(nextPos);
  }

  // EVENTS

  Future<int> commit(Verse verse) {
    print('commit verse ${verse.reference}');
    verse.committedOn = DateTime.now();
    verse.dueOn = verse.committedOn;
    verse.level = 0;
    return _verseRepository.update(verse);
  }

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
    return _verseRepository.update(verse);
  }

  Future<int> relearn(Verse verse) {
    print('relearn verse ${verse.reference}');
    final DateTime now = DateTime.now();
    verse.reviewedOn = now;
    verse.dueOn = now;
    verse.level = 0;
    return _verseRepository.update(verse);
  }

  Future<int> moveToDue(Verse verse) {
    print('make verse due ${verse.reference}');
    verse.dueOn = DateTime.now();
    return _verseRepository.update(verse);
  }

  Future<int> moveToNew(Verse verse) {
    print('make verse new ${verse.reference}');
    verse.committedOn = null;
    verse.dueOn = null;
    verse.reviewedOn = null;
    verse.level = null;
    return _verseRepository.update(verse);
  }

  _addSampleData(bool isEmpty) async {
    if (isEmpty) {
      await _verseRepository.insert(Verse(
          reference: "Genesis 39:20-21",
          source: "ESV",
          topic: "The Lord Being with You",
          passage: """And Joseph's master took him and put him into the prison, 
the place where the king’s prisoners were confined,
and he was there in prison.
But the Lord was with Joseph
and showed him steadfast love"""));
      await _verseRepository.insert(Verse(
          reference: "Isaiah 66:12-13",
          source: "ESV",
          topic: "Motherly Comfort",
          passage: """Behold, I will extend peace to her like a river,
and the glory of the nations like an overflowing stream;
and you shall nurse, you shall be carried upon her hip,
and bounced upon her knees.
As one whom his mother comforts,
so I will comfort you;
you shall be comforted in Jerusalem."""));
      await _verseRepository.insert(Verse(
          reference: "Luke 23:42",
          source: "NIV",
          topic: "Remember Me",
          passage:
              """And he said, “Jesus, remember me when you come into your kingdom.”"""));
      await _verseRepository.insert(Verse(
          reference: "Revelation 22:17",
          source: "NLT",
          topic: "Water",
          passage: """Let anyone who is thirsty come. 
Let anyone who desires
drink freely from the water of life."""));
      await _verseRepository.insert(Verse(
          reference: "1 Corinthians 13:1-13",
          source: "ESV",
          topic: "Love",
          passage: """1 If I speak in the tongues of men and of angels, but have not love, I am a noisy gong or a clanging cymbal. 2 And if I have prophetic powers, and understand all mysteries and all knowledge, and if I have all faith, so as to remove mountains, but have not love, I am nothing. 3 If I give away all I have, and if I deliver up my body to be burned,1 but have not love, I gain nothing. 4 Love is patient and kind; love does not envy or boast; it is not arrogant 5 or rude. It does not insist on its own way; it is not irritable or resentful;2 6 it does not rejoice at wrongdoing, but rejoices with the truth. 7 Love bears all things, believes all things, hopes all things, endures all things. 8 Love never ends. As for prophecies, they will pass away; as for tongues, they will cease; as for knowledge, it will pass away. 9 For we know in part and we prophesy in part, 10 but when the perfect comes, the partial will pass away. 11 When I was a child, I spoke like a child, I thought like a child, I reasoned like a child. When I became a man, I gave up childish ways. 12 For now we see in a mirror dimly, but then face to face. Now I know in part; then I shall know fully, even as I have been fully known. 
So now faith, hope, and love abide, these three; but the greatest of these is love."""));
    }
    fetchVerses();
  }
}
