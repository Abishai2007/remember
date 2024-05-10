import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:time_machine/time_machine_text_patterns.dart';

class FileExportService {
  static final FileExportService _instance = FileExportService._internal();

  factory FileExportService() {
    return _instance;
  }

  FileExportService._internal();

  Future<void> writeCsv(List<VerseEntity> verses) async {
    final csv = encode(verses);
    await _write(csv);
    await _shareFile();
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/$_fileName.csv');
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  String get _fileName {
    return di<CurrentAccount>().name.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
  }

  String encode(List<VerseEntity> verses) {
    final rows = [_header, ...verses.map((v) => encodeVerse(v))];
    return const ListToCsvConverter().convert(rows);
  }

  List<String> encodeVerse(VerseEntity v) {
    return [
      v.reference,
      v.passage,
      v.source ?? '',
      v.topic ?? '',
      v.commit == null ? '' : LocalDatePattern.iso.format(v.commit!),
      v.review == null ? '' : LocalDatePattern.iso.format(v.review!),
      v.level.toString(),
      v.tags.values.join('; '),
      v.image ?? '',
    ];
  }

  List<String> get _header {
    return [
      L10n.current.t8('Verse.reference'),
      L10n.current.t8('Verse.passage'),
      L10n.current.t8('Verse.source'),
      L10n.current.t8('Verse.topic'),
      L10n.current.t8('Verse.commit'),
      L10n.current.t8('Verse.review'),
      L10n.current.t8('Verse.level'),
      L10n.current.t8('Tags.title'),
      L10n.current.t8('Verse.image'),
    ];
  }

  Future<File> _write(String text) async {
    final file = await _localFile;

    // Write the file
    return file.writeAsString(text);
  }

  Future<void> _shareFile() async {
    final path = await _localPath;
    await Share.shareXFiles([XFile('$path/$_fileName.csv')]);
  }
}
