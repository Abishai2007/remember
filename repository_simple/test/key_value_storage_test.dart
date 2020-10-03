// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:key_value_store/key_value_store.dart';
import 'package:mockito/mockito.dart';
import 'package:repository_core/repository_core.dart';
import 'package:test/test.dart';

import '../lib/src/verses_key_value_storage.dart';

class MockKeyValueStore extends Mock implements KeyValueStore {}

void main() {
  group('KeyValueStorage', () {
    final store = MockKeyValueStore();
    final verses = [
      Verse(
        'Reference',
        'Passage',
      )
    ];
    final versesJson =
        '{"verses":[{"reference":"Reference","passage":"Passage","source":"",'
        '"topic":"","image":"","committed":null,"due":null,"review":null,'
        '"level":null,"id":97814775799639,"modified":1601717360497}]}';
    final storage = VersesKeyValueStorage('T', store);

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
