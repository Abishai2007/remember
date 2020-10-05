// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:io';

import 'package:test/test.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';

void main() {
  group('FileStorage', () {
    final verses = [Verse('Task', id: 1, note: 'Hallo', complete: false)];
    final directory = Directory.systemTemp.createTemp('__storage_test__');
    final storage = FileStorage(
      '_test_tag_',
      () => directory,
    );

    tearDownAll(() async {
      final tempDirectory = await directory;

      tempDirectory.deleteSync(recursive: true);
    });

    test('Should persist VerseEntities to disk', () async {
      final file = await storage.saveVerses(verses);

      expect(file.existsSync(), isTrue);
    });

    test('Should load VerseEntities from disk', () async {
      final loadedVerses = await storage.loadVerses();

      expect(loadedVerses, verses);
    });
  });
}
