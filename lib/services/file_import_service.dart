import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:csv/csv.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_charset_detector/flutter_charset_detector.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class FileImportService {
  static final FileImportService _instance = FileImportService._internal();

  factory FileImportService() {
    return _instance;
  }

  FileImportService._internal();

  Future<List<VerseEntity>> read(List<TagEntity> newTags) async {
    final import = await _read();
    late List<VerseEntity> list;
    if (import.importText == null) {
      list = [];
    } else if (import.isLegacyImport) {
      list = await decodeLegacy(import.importText.toString(), newTags);
    } else {
      list = await decodeCsv(import.importText.toString(), newTags);
    }
    return list;
  }

  @visibleForTesting
  Future<List<VerseEntity>> decodeCsv(String text, List<TagEntity> newTags) async {
    // Normalize line endings to \n for consistent CSV parsing
    // This handles mixed line endings (\r\n, \r, \n) while preserving \n inside CSV quoted fields
    final rows = const CsvToListConverter()
        .convert<String>(text.replaceAll('\r\n', '\n').replaceAll('\r', '\n'),
                 shouldParseNumbers: false,
                 eol: '\n');

    // Process in batches to avoid blocking main thread
    List<VerseEntity> verses = [];
    const batchSize = 50; // Process 50 rows at a time

    for (int i = 1; i < rows.length; i += batchSize) {
      final end = (i + batchSize > rows.length) ? rows.length : i + batchSize;
      final batch = rows.sublist(i, end);

      // Yield control back to main thread between batches
      await Future.delayed(Duration.zero);

      // Filter out empty/invalid rows (e.g., from trailing blank lines)
      verses.addAll(batch
          .where((row) => row.length >= 2 && row[0].toString().isNotEmpty)
          .map((row) => decodeVerse(row, newTags)));
    }

    return verses;
  }

  @visibleForTesting
  Future<List<VerseEntity>> decodeLegacy(String text, List<TagEntity> newTags) async {
    final List<String> blocks = text.split(RegExp(r'\n(?=R:)'));
    List<VerseEntity> verses = [];

    if (blocks.isNotEmpty) {
      const batchSize = 20; // Process 20 blocks at a time

      for (int i = 0; i < blocks.length; i += batchSize) {
        final end = (i + batchSize > blocks.length) ? blocks.length : i + batchSize;
        final batch = blocks.sublist(i, end);

        // Yield control back to main thread between batches
        await Future.delayed(Duration.zero);

        for (String thisV in batch) {
          final verse = _decodeLegacyVerse(thisV, newTags);
          if (verse != null) {
            verses.add(verse);
          }
        }
      }
    }

    return verses;
  }

  @visibleForTesting
  VerseEntity decodeVerse(List<String> row, List<TagEntity> newTags) {
    return VerseEntity(
      row[0],
      row[1],
      source: row.length < 3 || row[2].isEmpty ? null : row[2],
      topic: row.length < 4 || row[3].isEmpty ? null : row[3],
      commit: row.length < 5 || row[4].isEmpty ? null : LocalDate.parse(row[4]),
      review: row.length < 6 || row[5].isEmpty ? null : LocalDate.parse(row[5]),
      level: row.length < 7 || row[6].isEmpty ? -1 : int.parse(row[6]),
      tags: row.length < 8 ? {} : _decodeTags(row[7], newTags),
      image: row.length < 9 || row[8].isEmpty ? null : row[8],
      note: row.length < 10 || row[9].isEmpty ? null : row[9],
      accountId: I<CurrentAccount>().id,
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
            review = LocalDate.parse(match?.namedGroup('text') as String);
            break;
          case 'L':
            level = int.parse((match)?.namedGroup('text') as String);
            break;
          case 'C':
            commit = LocalDate.parse(match?.namedGroup('text') as String);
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
    if (reference != null && passage != null) {
      verse = VerseEntity(
        reference,
        passage,
        source: source,
        topic: topic,
        commit: commit,
        review: review,
        level: level ?? -1,
        tags: (tags == null ? const {} : _decodeTags(tags, newTags)),
        accountId: I<CurrentAccount>().id,
      );
    } else {
      verse = null;
    }
    return verse;
  }

  Map<int, String?> _decodeTags(String text, List<TagEntity> newTags) {
    final state = I<TagsBloc>().state;
    if (state is! EntitiesLoadSuccess<TagEntity>) return {}; // RETURN
    final tags = <int, String?>{};
    text.split(RegExp(r';\s*')).forEach((item) {
      var tag = (state.items + newTags).firstWhereOrNull(
          (entity) => entity.label == item && !entity.deleted);
      if (tag == null && item.trim().isNotEmpty) {
        tag = TagEntity(item, accountId: I<CurrentAccount>().id);
        newTags.add(tag);
      }
      if (tag != null) {
        tags[tag.id] = tag.label;
      }
    });
    return tags;
  }

  Future<({bool isLegacyImport, String? importText})> _read() async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'text',
      extensions: <String>['txt', 'csv'],
      uniformTypeIdentifiers: <String>[
        'public.plain-text',
        'public.comma-separated-values-text',
      ],
    );
    final XFile? file = await openFile(
      acceptedTypeGroups: <XTypeGroup>[typeGroup],
    );
    if (file == null) {
      // Operation was canceled by the user.
      return (isLegacyImport: false, importText: null);
    }
    bool isLegacyImport = file.name.endsWith('.txt');

    // Read file as bytes
    final bytes = await file.readAsBytes();

    // Detect charset and decode
    DecodingResult result = await CharsetDetector.autoDecode(bytes);
    String text = result.string;
    return (isLegacyImport: isLegacyImport, importText: text);
  }
}
