// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:mockito/mockito.dart';
import 'package:test/test.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';

class MockVersesRepository extends Mock implements VersesRepository {}

void main() {
  group('ReactiveVersesRepository', () {
    List<Verse> createVerses([String task = 'Task']) {
      return [
        Verse(task, id: 1, note: 'Hallo', complete: false),
        Verse(task, id: 2, note: 'Friend', complete: false),
        Verse(task, id: 3, note: 'Yo', complete: false),
      ];
    }

    test('should load verses from the base repo and send them to the client',
        () {
      final verses = createVerses();
      final repository = MockVersesRepository();
      final reactiveRepository = ReactiveLocalStorageRepository(
        repository: repository,
        seedValue: verses,
      );

      when(repository.loadVerses())
          .thenAnswer((_) => Future.value(<Verse>[]));

      expect(reactiveRepository.verses(), emits(verses));
    });

    test('should only load from the base repo once', () {
      final verses = createVerses();
      final repository = MockVersesRepository();
      final reactiveRepository = ReactiveLocalStorageRepository(
        repository: repository,
        seedValue: verses,
      );

      when(repository.loadVerses()).thenAnswer((_) => Future.value(verses));

      expect(reactiveRepository.verses(), emits(verses));
      expect(reactiveRepository.verses(), emits(verses));

      verify(repository.loadVerses()).called(1);
    });

    test('should add verses to the repository and emit the change', () async {
      final verses = createVerses();
      final repository = MockVersesRepository();
      final reactiveRepository = ReactiveLocalStorageRepository(
        repository: repository,
        seedValue: [],
      );

      when(repository.loadVerses())
          .thenAnswer((_) => Future.value(<Verse>[]));
      when(repository.saveVerses(verses)).thenAnswer((_) => Future.value());

      await reactiveRepository.addNewVerse(verses.first);

      verify(repository.saveVerses(any));
      expect(reactiveRepository.verses(), emits([verses.first]));
    });

    test('should update a verse in the repository and emit the change',
        () async {
      final verses = createVerses();
      final repository = MockVersesRepository();
      final reactiveRepository = ReactiveLocalStorageRepository(
        repository: repository,
        seedValue: verses,
      );
      final update = createVerses('task');

      when(repository.loadVerses()).thenAnswer((_) => Future.value(verses));
      when(repository.saveVerses(any)).thenAnswer((_) => Future.value());

      await reactiveRepository.updateVerse(update.first);

      verify(repository.saveVerses(any));
      expect(
        reactiveRepository.verses(),
        emits([update[0], verses[1], verses[2]]),
      );
    });

    test('should remove verses from the repo and emit the change', () async {
      final repository = MockVersesRepository();
      final verses = createVerses();
      final reactiveRepository = ReactiveLocalStorageRepository(
        repository: repository,
        seedValue: verses,
      );
      final future = Future.value(verses);

      when(repository.loadVerses()).thenAnswer((_) => future);
      when(repository.saveVerses(any)).thenAnswer((_) => Future.value());

      await reactiveRepository.deleteVerse([verses.first.id, verses.last.id]);

      verify(repository.saveVerses(any));
      expect(reactiveRepository.verses(), emits([verses[1]]));
    });
  });
}
