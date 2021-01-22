// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:repository_core/repository_core.dart';

/// Loads and saves a List of Verses using a text file stored on the device.
///
/// Note: This class has no direct dependencies on any Flutter dependencies.
/// Instead, the `getDirectory` method should be injected. This allows for
/// testing.
class FileStorage implements VersesRepository {
  final String tag;
  final Future<Directory> Function() getDirectory;

  const FileStorage(
    this.tag,
    this.getDirectory,
  );

  @override
  Future<List<VerseEntity>> load({ int account }) async {
    final file = await _getLocalFile();
    final string = await file.readAsString();
    final json = JsonDecoder().convert(string);
    final verses = (json['verses'])
        .map<VerseEntity>((verse) => VerseEntity.fromJson(verse))
        .toList();

    return verses;
  }

  @override
  Future<File> save(List<VerseEntity> verses) async {
    final file = await _getLocalFile();

    return file.writeAsString(JsonEncoder().convert({
      'verses': verses.map((verse) => verse.toJson()).toList(),
    }));
  }

  Future<File> _getLocalFile() async {
    final dir = await getDirectory();

    return File('${dir.path}/ArchSampleStorage__$tag.json');
  }

  Future<FileSystemEntity> clean() async {
    final file = await _getLocalFile();

    return file.delete();
  }

  @override
  Future create(VerseEntity entity) {
    // TODO: implement create
    throw UnimplementedError();
  }

  @override
  Future<VerseEntity> read(int id) {
    // TODO: implement read
    throw UnimplementedError();
  }

  @override
  Future update(VerseEntity entity) {
    // TODO: implement update
    throw UnimplementedError();
  }
}
