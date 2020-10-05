// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:key_value_store/key_value_store.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';

class MockKeyValueStore extends Mock implements KeyValueStore {}

void main() {
  group('KeyValueStorage', () {
    final store = MockKeyValueStore();
    final verses = [Verse('Reference', 'Hallo', id: 1, due: true)];
    final versesJson =
        '{"verses":[{"due":true,"reference":"Reference","passage":"Hallo","id":1}]}';
    final storage = KeyValueStorage('T', store);

    test('Should persist VerseEntities to the store', () async {
      await storage.saveVerses(verses);

      verify(store.setString('T', versesJson));
    });

    test('Should load VerseEntities from disk', () async {
      when(store.getString('T')).thenReturn(versesJson);

      expect(await storage.loadVerses(), verses);
    });
  });
}
