// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:mockito/mockito.dart';
import 'package:test/test.dart';
import 'package:repository_core/repository_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';

/// We create two Mocks for our Web Client and File Storage. We will use these
/// mock classes to verify the behavior of the VersesRepository.
class MockFileStorage extends Mock implements FileStorage {}

class MockWebClient extends Mock implements WebClient {}

void main() {
  group('VersesRepository', () {
    List<VerseEntity> createVerses() {
      return [VerseEntity('Reference', 'Hallo', id: 1)];
    }

    test(
        'should load verses from File Storage if they exist without calling the web client',
        () {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = LocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      // We'll use our mock throughout the tests to set certain conditions. In
      // this first test, we want to mock out our file storage to return a
      // list of Verses that we define here in our test!
      when(fileStorage.load()).thenAnswer((_) => Future.value(verses));

      expect(repository.load(), completion(verses));
      verifyNever(webClient.load());
    });

    test(
        'should fetch verses from the Web Client if the file storage throws a synchronous error',
        () async {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = LocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      // In this instance, we'll ask our Mock to throw an error. When it does,
      // we expect the web client to be called instead.
      when(fileStorage.load()).thenThrow('Uh ohhhh');
      when(webClient.load()).thenAnswer((_) => Future.value(verses));

      // We check that the correct verses were returned, and that the
      // webClient.loadVerses method was in fact called!
      expect(await repository.load(), verses);
      verify(webClient.load());
    });

    test(
        'should fetch verses from the Web Client if the File storage returns an async error',
        () async {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = LocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      when(fileStorage.load()).thenThrow(Exception('Oh no.'));
      when(webClient.load()).thenAnswer((_) => Future.value(verses));

      expect(await repository.load(), verses);
      verify(webClient.load());
    });

    test('should persist the verses to local disk and the web client', () {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = LocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      when(fileStorage.save(verses))
          .thenAnswer((_) => Future.value(File('falsch')));
      when(webClient.save(verses)).thenAnswer((_) => Future.value(true));

      // In this case, we just want to verify we're correctly persisting to all
      // the storage mechanisms we care about.
      expect(repository.save(verses), completes);
      verify(fileStorage.save(verses));
      verify(webClient.save(verses));
    });
  });
}
