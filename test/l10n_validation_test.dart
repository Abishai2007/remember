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
  });
}
