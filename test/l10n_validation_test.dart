import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('L10n JSON validation', () {
    test('All l10n JSON files should be valid JSON', () async {
      final l10nDir = Directory('assets/l10n');
      expect(l10nDir.existsSync(), isTrue,
          reason: 'assets/l10n directory should exist');

      final jsonFiles = l10nDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList();

      expect(jsonFiles, isNotEmpty,
          reason: 'Should have at least one l10n JSON file');

      final errors = <String>[];

      for (final file in jsonFiles) {
        final fileName = p.basename(file.path);
        try {
          final content = file.readAsStringSync();
          json.decode(content);
        } on FormatException catch (e) {
          errors.add('$fileName: ${e.message}');
        }
      }

      expect(errors, isEmpty,
          reason: 'All l10n JSON files should be valid.\n'
              'Invalid files:\n${errors.join('\n')}');
    });

    test('all language files contain Note.* keys', () {
      final l10nDir = Directory('assets/l10n');
      expect(l10nDir.existsSync(), isTrue,
          reason: 'assets/l10n directory should exist');

      final jsonFiles = l10nDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json') && !f.path.contains('_books.json'))
          .toList();

      expect(jsonFiles, isNotEmpty,
          reason: 'Should have at least one l10n JSON file');

      final requiredKeys = [
        'Button.close',
        'Note.add',
        'Note.empty',
        'Note.hint',
        'Note.linkCannotOpen',
        'Note.title',
        'Verse.note',
      ];

      final missingKeys = <String, List<String>>{};

      for (final file in jsonFiles) {
        final fileName = p.basename(file.path);
        final content = file.readAsStringSync();
        final jsonData = json.decode(content) as Map<String, dynamic>;

        for (final key in requiredKeys) {
          if (!jsonData.containsKey(key)) {
            missingKeys.putIfAbsent(fileName, () => []).add(key);
          }
        }
      }

      expect(missingKeys, isEmpty,
          reason: 'All language files should contain note-related keys.\n'
              'Missing keys:\n${missingKeys.entries.map((e) => '${e.key}: ${e.value.join(", ")}').join('\n')}');
    });
  });
}
