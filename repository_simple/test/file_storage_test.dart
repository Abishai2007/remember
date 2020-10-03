// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:io';

import 'package:repository_core/repository_core.dart';
import 'package:test/test.dart';

import '../lib/src/verses_file_storage.dart';

void main() {
  group('FileStorage', () {
    final verses = [Verse('Reference', 'Passage',)];
    final directory = Directory.systemTemp.createTemp('__storage_test__');
    final storage = VersesFileStorage(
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
      await storage.saveVerses(verses);
      final loadedVerses = await storage.loadVerses();

      expect(loadedVerses, verses);
    });
  });
}
