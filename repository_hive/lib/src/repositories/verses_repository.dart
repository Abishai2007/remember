import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository_hive/src/model_adapters/verse_adapter.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

class VersesRepositoryHive implements VersesRepository {
  static final VersesRepositoryHive _instance =
      VersesRepositoryHive._internal();

  factory VersesRepositoryHive() {
    return _instance;
  }

  VersesRepositoryHive._internal();

  Box<Verse> _box;

  Future<Box<Verse>> getBox() async {
    await Hive.initFlutter();
    Hive.registerAdapter(VerseAdapter());
    return Hive.openBox('verses');
  }

  @override
  Future<List<Verse>> loadVerses() async {
    if (_box == null) _box = await getBox();
    return _box.values.isNotEmpty ? _box.values.toList() : sample();
  }

  @override
  Future saveVerses(List<Verse> verses) async {
    if (_box == null) _box = await getBox();
    final entries = Map<String, Verse>.fromIterable(verses,
        key: (v) => v.id.toString(), value: (v) => v);
    await _box.putAll(entries);
  }

  List<Verse> sample() {
    return [
      Verse(
        'Joshua 1:8',
        'This Book of the Law shall not depart from your mouth, but you shall meditate on it day and night, so that you may be careful to do according to all that is written in it.'
            'For then you will make your way prosperous, and then you will have good success.',
        source: 'ESV',
        topic: 'Word of God',
        level: null,
        id: 1,
        commit: LocalDate.today(),
      ),
      Verse(
        'Isaiah 12:1',
        'In that day you will sing:'
            '“I will praise you, O Lord!'
            'You were angry with me, but not any more.'
            'Now you comfort me.',
        source: 'NIV',
        topic: 'Comfort',
        level: 3,
        id: 2,
      ),
      Verse(
        '1 Kings 18:21',
        'How long will you go limping between two different opinions? '
            'If the Lord is God, follow him;'
            'but if Baal, then follow him.',
        level: 0,
        id: 3,
        commit: LocalDate.today().subtractDays(10),
        review: LocalDate.today(),
      ),
      Verse(
        'Psalm 16:11',
        'Lord, You will show me the way of life.',
        source: 'NIVUK',
        level: 23,
        id: 4,
      ),
      Verse(
        'Luke 23:42',
        'And he said, “Jesus, remember me when you come into your kingdom.”',
        topic: 'Remember Me',
        level: 12,
        id: 5,
        commit: LocalDate.today().subtractDays(10),
        review: LocalDate.today().subtractDays(4),
      ),
    ];
  }
}
