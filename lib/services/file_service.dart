import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:time_machine/time_machine.dart';
import 'package:time_machine/time_machine_text_patterns.dart';

class FileService {
  static final FileService _instance = FileService._internal();

  factory FileService() {
    return _instance;
  }

  FileService._internal();

  Future<void> writeCsv(List<VerseEntity> verses) async {
    final csv = _encode(verses);
    await _write(csv);
    await _shareFile();
  }

  Future<List<VerseEntity>> read(List<TagEntity> newTags) async {
    final import = await _read();
    late List<VerseEntity> list;
    if (import.importText == null) {
      list = [];
    } else if (import.legacyImportFlag) {
      list = _decodeLegacy(import.importText.toString(), newTags);
    } else {
      list = _decodeCsv(import.importText.toString(), newTags);
    }
    return list;
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/remember_me.csv');
  }

  String _encode(List<VerseEntity> verses) {
    final rows = [_header, ...verses.map((v) => _encodeVerse(v))];
    return const ListToCsvConverter().convert(rows);
  }

  List<VerseEntity> _decodeCsv(String text, List<TagEntity> newTags) {
    final rows = const CsvToListConverter()
        .convert<String>(text, shouldParseNumbers: false);
    final verses =
        rows.skip(1).map((row) => _decodeVerse(row, newTags)).toList();
    return verses;
  }

  List<VerseEntity> _decodeLegacy(String text, List<TagEntity> newTags) {
    final List<String> blocks = text.split(RegExp(r'(\r?\n)\1'));
    List<VerseEntity> verses = [];
    if (blocks.isNotEmpty) {
      VerseEntity? verse;
      for (String thisV in blocks) {
        verse = _decodeLegacyVerse(thisV, newTags);
        if (verse != null) {
          verses.add(verse);
        }
      }
    } else {
      verses = [];
    }
    return verses;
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

  List<String> _encodeVerse(VerseEntity v) {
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

  VerseEntity _decodeVerse(List<String> row, List<TagEntity> newTags) {
    return VerseEntity(
      row[0],
      row[1],
      source: row[2].isEmpty ? null : row[2],
      topic: row[3].isEmpty ? null : row[3],
      commit: row[4].isEmpty ? null : LocalDatePattern.iso.parse(row[4]).value,
      review: row[5].isEmpty ? null : LocalDatePattern.iso.parse(row[5]).value,
      level: row[6].isEmpty ? -1 : int.parse(row[6]),
      tags: _decodeTags(row[7], newTags),
      image: row[8].isEmpty ? null : row[8],
      accountId: di<CurrentAccount>().id,
    );
  }

  VerseEntity? _decodeLegacyVerse(String block, List<TagEntity> newTags) {
    List<String> lines = block.split(RegExp(r'(\r?\n)'));
    const delimiterPattern = r'^(?<delimiter>[RQTPVLDCS]):\s(?<text>.+)$';
    final delimiterExp = RegExp(delimiterPattern);
    String? reference;
    String? source;
    String? topic;
    String? passage;
    LocalDate? commit;
    LocalDate? review;
    int? level;
    String? tags;
    late final VerseEntity? verse;
    for (final line in lines) {
      if (delimiterExp.hasMatch(line)) {
        RegExpMatch? match = delimiterExp.firstMatch(line);
        switch (match?.namedGroup('delimiter')) {
          case 'R':
            reference = match?.namedGroup('text');
            break;
          case 'Q':
            source = match?.namedGroup('text');
            break;
          case 'T':
            topic = match?.namedGroup('text');
            break;
          case 'P':
            passage = match?.namedGroup('text');
            break;
          case 'V':
            review = LocalDatePattern.iso
                .parse(match?.namedGroup('text') as String)
                .value;
            break;
          case 'L':
            level = int.parse((match)?.namedGroup('text') as String);
            break;
          case 'C':
            commit = LocalDatePattern.iso
                .parse(match?.namedGroup('text') as String)
                .value;
            break;
          case 'S':
            tags = match?.namedGroup('text');
            break;
          default:
            debugPrint('Unknown legacy import: $line');
        }
      } else {
        // it's a following line of a multi-line passage
        passage = "$passage\n$line";
      }
    }
    if (reference != null && passage != null && source != null) {
      verse = VerseEntity(
        reference,
        passage,
        source: source,
        topic: topic,
        commit: commit,
        review: review,
        level: level ?? -1,
        tags: (tags == null ? const {} : _decodeTags(tags, newTags)),
        accountId: di<CurrentAccount>().id,
      );
    } else {
      verse = null;
    }
    return verse;
  }

  Map<int, String?> _decodeTags(String text, List<TagEntity> newTags) {
    final state = di<TagsBloc>().state;
    if (state is! EntitiesLoadSuccess<TagEntity>) return {}; // RETURN
    final tags = <int, String?>{};
    text.split(RegExp(r';\s*')).forEach((item) {
      var tag = (state.items + newTags).firstWhereOrNull(
          (entity) => entity.label == item && !entity.deleted);
      if (tag == null && item.trim().isNotEmpty) {
        tag = TagEntity(item, accountId: di<CurrentAccount>().id);
        newTags.add(tag);
      }
      if (tag != null) {
        tags[tag.id] = tag.label;
      }
    });
    return tags;
  }

  Future<File> _write(String text) async {
    final file = await _localFile;

    // Write the file
    return file.writeAsString(text);
  }

  Future<({bool legacyImportFlag, String? importText})> _read() async {
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    if (result?.files.single.path == null) {
      return (legacyImportFlag: false, importText: ""); // RETURN
    }
    File file = File(result!.files.single.path!);
    bool legacyImport = file.path.split(".").last == 'txt';
    String? text = await file.readAsString();
    return (legacyImportFlag: legacyImport, importText: text);
  }

  Future<void> _shareFile() async {
    final path = await _localPath;
    await Share.shareXFiles([XFile('$path/remember_me.csv')]);
  }
}
