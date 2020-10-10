import 'package:remem_me/models/models.dart';
import 'package:verses_repository_core/verses_repository_core.dart';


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
      return true;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  List<Verse> mapVersesToBoxDue(List<Verse> verses, VerseOrder order) {
    final result = verses.where((verse) {
      return verse.due;
    }).toList();
    result.sort(compare(order));
    return result;
  }


  List<Verse> mapVersesToBoxKnown(List<Verse> verses, VerseOrder order) {
    final result = verses.where((verse) {
      return !verse.due;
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
}