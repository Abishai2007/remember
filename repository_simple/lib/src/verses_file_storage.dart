import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:repository_core/repository_core.dart';


/// Loads and saves a List of Verses using a text file stored on the device.
///
/// Note: This class has no direct dependencies on any Flutter dependencies.
/// Instead, the `getDirectory` method should be injected. This allows for
/// testing.
class VersesFileStorage implements VersesRepository {
  final String tag;
  final Future<Directory> Function() getDirectory;

  const VersesFileStorage(
    this.tag,
    this.getDirectory,
  );

  @override
  Future<List<Verse>> loadVerses() async {
    final file = await _getLocalFile();
    final string = await file.readAsString();
    final json = JsonDecoder().convert(string);
    final verses = (json['verses'])
        .map<Verse>((verse) => Verse.fromJson(verse))
        .toList();

    return verses;
  }

  @override
  Future<File> saveVerses(List<Verse> verses) async {
    final file = await _getLocalFile();

    return file.writeAsString(JsonEncoder().convert({
      'verses': verses.map((verse) => verse.toJson()).toList(),
    }));
  }

  Future<File> _getLocalFile() async {
    final dir = await getDirectory();

    return File('${dir.path}/RememMeStorage__$tag.json');
  }

  Future<FileSystemEntity> clean() async {
    final file = await _getLocalFile();

    return file.delete();
  }
}
