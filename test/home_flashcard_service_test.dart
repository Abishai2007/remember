import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/home_flashcard_service.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

Verse _verse(int id) => Verse('ref$id', 'passage$id', id: id);

void main() {
  setUpAll(() {
    final settings = MockSettings();
    when(() => settings.deviceId).thenReturn(0);
    I.registerSingleton<Settings>(settings);
  });

  group('batchWindow', () {
    late List<Verse> verses;

    setUp(() {
      verses = List.generate(10, (i) => _verse(i));
    });

    test('skips batching when batchSize covers entire list', () {
      final (result, index) = HomeFlashcardService.batchWindow(verses, 3, 10);
      expect(identical(result, verses), isTrue,
          reason: 'should return the same list instance, not a copy');
      expect(index, 3);
    });

    test('selected verse is at returned index after windowing', () {
      final selected = 5;
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, selected, 4);
      expect(result[index], verses[selected],
          reason: 'adjusted index must point to the originally selected verse');
    });

    test('selected verse is at returned index after clamping', () {
      final selected = 8;
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, selected, 4);
      expect(result[index], verses[selected],
          reason: 'adjusted index must point to the originally selected verse');
    });

    test('window of 4 starting in middle contains expected verses', () {
      final (result, _) = HomeFlashcardService.batchWindow(verses, 5, 4);
      expect(result.map((v) => v.id), [5, 6, 7, 8]);
    });

    test('window clamps to list end when index is near end', () {
      final (result, _) = HomeFlashcardService.batchWindow(verses, 8, 4);
      expect(result.map((v) => v.id), [6, 7, 8, 9],
          reason: 'window should slide back to fit within list bounds');
    });

    test('batchSize of 1 extracts single selected verse', () {
      final (result, index) =
          HomeFlashcardService.batchWindow(verses, 7, 1);
      expect(result.length, 1);
      expect(result[index], verses[7]);
    });
  });
}
