// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:mockito/mockito.dart';
import 'package:repository_core/repository_core.dart';
import 'package:test/test.dart';

import '../lib/src/verses_file_storage.dart';
import '../lib/src/verses_repository.dart';
import '../lib/src/verses_web_client.dart';


/// We create two Mocks for our Web Client and File Storage. We will use these
/// mock classes to verify the behavior of the VersesRepository.
class MockFileStorage extends Mock implements VersesFileStorage {}

class MockWebClient extends Mock implements VersesWebClient {}

void main() {
  group('VersesRepository', () {
    List<Verse> createVerses() {
      return [Verse('Reference', 'Passage',)];
    }

    test(
        'should load verses from File Storage if they exist without calling the web client',
        () {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = VersesLocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      // We'll use our mock throughout the tests to set certain conditions. In
      // this first test, we want to mock out our file storage to return a
      // list of Verses that we define here in our test!
      when(fileStorage.loadVerses()).thenAnswer((_) => Future.value(verses));

      expect(repository.loadVerses(), completion(verses));
      verifyNever(webClient.loadVerses());
    });

    test(
        'should fetch verses from the Web Client if the file storage throws a synchronous error',
        () async {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = VersesLocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      // In this instance, we'll ask our Mock to throw an error. When it does,
      // we expect the web client to be called instead.
      when(fileStorage.loadVerses()).thenThrow('Uh ohhhh');
      when(webClient.loadVerses()).thenAnswer((_) => Future.value(verses));

      // We check that the correct verses were returned, and that the
      // webClient.loadVerses method was in fact called!
      expect(await repository.loadVerses(), verses);
      verify(webClient.loadVerses());
    });

    test(
        'should fetch verses from the Web Client if the File storage returns an async error',
        () async {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = VersesLocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      when(fileStorage.loadVerses()).thenThrow(Exception('Oh no.'));
      when(webClient.loadVerses()).thenAnswer((_) => Future.value(verses));

      expect(await repository.loadVerses(), verses);
      verify(webClient.loadVerses());
    });

    test('should persist the verses to local disk and the web client', () {
      final fileStorage = MockFileStorage();
      final webClient = MockWebClient();
      final repository = VersesLocalStorageRepository(
        localStorage: fileStorage,
        webClient: webClient,
      );
      final verses = createVerses();

      when(fileStorage.saveVerses(verses))
          .thenAnswer((_) => Future.value(File('falsch')));
      when(webClient.saveVerses(verses)).thenAnswer((_) => Future.value(true));

      // In this case, we just want to verify we're correctly persisting to all
      // the storage mechanisms we care about.
      expect(repository.saveVerses(verses), completes);
      verify(fileStorage.saveVerses(verses));
      verify(webClient.saveVerses(verses));
    });
  });
}
