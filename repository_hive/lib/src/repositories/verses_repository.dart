import 'dart:io';

import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:repository_hive/src/model_adapters/verse_adapter.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

class HiveRepository implements VersesRepository {
  static final HiveRepository _instance = HiveRepository._internal();

  factory HiveRepository() {
    return _instance;
  }

  HiveRepository._internal();

  Box<Verse> _box;

  Future<Box<Verse>> getBox() async {
    Directory directory = await getApplicationDocumentsDirectory();
    Hive
      ..init(directory.path)
      ..registerAdapter(VerseAdapter());
    return Hive.openBox('verses');
  }

  @override
  Future<List<Verse>> loadVerses() async {
    if (_box == null) _box = await getBox();
    if(_box.values.isNotEmpty) return _box.values.toList();
    return [
      Verse(
        'Joshua 1:8',
        'This Book of the Law shall not depart from your mouth, but you shall meditate on it day and night, so that you may be careful to do according to all that is written in it.'
            'For then you will make your way prosperous, and then you will have good success.',
        id: 1,
        due: false,
      ),
      Verse(
        'Isaiah 12:1',
        'In that day you will sing:'
            '“I will praise you, O Lord!'
            'You were angry with me, but not any more.'
            'Now you comfort me.',
        id: 2,
        due: false,
      ),
      Verse(
        '1 Kings 18:21',
        'How long will you go limping between two different opinions? '
            'If the Lord is God, follow him;'
            'but if Baal, then follow him.',
        id: 3,
        due: true,
      ),
      Verse(
        'Psalm 16:11',
        'Lord, You will show me the way of life.',
        id: 4,
        due: false,
      ),
      Verse(
        'Luke 23:42',
        'And he said, “Jesus, remember me when you come into your kingdom.”',
        id: 5,
        due: true,
      ),
    ];
  }

  @override
  Future saveVerses(List<Verse> verses) async {
    if (_box == null) _box = await getBox();
    final entries = Map<String, Verse>.fromIterable(verses, key: (v) => v.id.toString(), value: (v) => v);
    await _box.putAll(entries);
  }

}