import 'package:app_core/app_core.dart';
import 'package:diacritic/diacritic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/bible_version_bottom_sheet.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:repository/repository.dart';

import '../shared_mocks.dart';

class MockBibleService extends Mock implements BibleService {}

class MockCurrentAccount extends Mock implements CurrentAccount {
  @override
  Locale get language => const Locale('en');

  @override
  Locale get langRef => const Locale('en');
}

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;
  late MockCurrentAccount mockCurrentAccount;
  late MockBibleService mockBibleService;

  // Test data with specific patterns to test filtering logic
  final testVersions = {
    'ESV': BibleVersion('English Standard Version', 'ESV', null, null),
    'KJV': BibleVersion('King James Version', 'KJV', null, null),
    'NIV': BibleVersion('New International Version', 'NIV', null, null),
    'NASB': BibleVersion('New American Standard Bible', 'NASB', null, null),
  };

  setUpAll(() {
    registerFallbackValue(const Locale('en'));
  });

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();
    mockCurrentAccount = MockCurrentAccount();
    mockBibleService = MockBibleService();

    when(() => mockBibleService.versions).thenReturn(testVersions);
    when(() => mockBibleService.init(any(), checksApi: any(named: 'checksApi')))
        .thenAnswer((_) async {});

    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<BibleService>(mockBibleService);
  });

  tearDown(() => I.reset());

  Widget createTestWidget({
    Locale initialLanguage = const Locale('en'),
    Locale initialLangRef = const Locale('en'),
    String? initialVersion,
    required void Function(String) onVersionSelected,
    required void Function(Locale, Locale) onLanguagesChanged,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        LocaleNamesLocalizationsDelegate(),
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => BibleVersionBottomSheet(
                  initialLanguage: initialLanguage,
                  initialLangRef: initialLangRef,
                  initialVersion: initialVersion,
                  onVersionSelected: onVersionSelected,
                  onLanguagesChanged: onLanguagesChanged,
                ),
              );
            },
            child: const Text('Show Sheet'),
          ),
        ),
      ),
    );
  }

  group('BibleVersionBottomSheet - Filtering Logic', () {
    testWidgets('filters by version name (case insensitive)',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search with lowercase
      await tester.enterText(find.byType(TextField), 'king');
      await tester.pump();

      // Only KJV should match
      expect(find.text('King James Version'), findsOneWidget);
      expect(find.text('English Standard Version'), findsNothing);
      expect(find.text('New International Version'), findsNothing);
    });

    testWidgets('filters by version key (case insensitive)',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search by version key in uppercase
      await tester.enterText(find.byType(TextField), 'NASB');
      await tester.pump();

      // NASB should match
      expect(find.text('New American Standard Bible'), findsOneWidget);
      expect(find.text('King James Version'), findsNothing);
    });

    testWidgets('partial match works for both name and key',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search with partial text that matches multiple versions
      await tester.enterText(find.byType(TextField), 'New');
      await tester.pump();

      // NIV (New International) and NASB (New American) should match
      expect(find.text('New International Version'), findsOneWidget);
      expect(find.text('New American Standard Bible'), findsOneWidget);
      // Others should not match
      expect(find.text('King James Version'), findsNothing);
      expect(find.text('English Standard Version'), findsNothing);
    });

    testWidgets('empty search shows all versions',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Type something then clear
      await tester.enterText(find.byType(TextField), 'King');
      await tester.pump();
      expect(find.text('English Standard Version'), findsNothing);

      // Clear search
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();

      // All versions should be visible again
      expect(find.text('English Standard Version'), findsOneWidget);
      expect(find.text('King James Version'), findsOneWidget);
    });

    testWidgets('no matches shows empty state message',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search for non-existent version
      await tester.enterText(find.byType(TextField), 'xyz123nonexistent');
      await tester.pump();

      // Empty message should appear
      expect(find.text('Setting.speech.voice.noResults'), findsOneWidget);
      // No version list items should be visible
      expect(find.text('King James Version'), findsNothing);
    });
  });

  group('BibleVersionBottomSheet - Version Selection', () {
    testWidgets('onVersionSelected callback receives correct version key',
        (tester) async {
      String? selectedVersion;

      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (version) => selectedVersion = version,
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Tap on ESV
      await tester.tap(find.text('English Standard Version'));
      await tester.pumpAndSettle();

      // Callback should receive 'ESV' (the key, not the name)
      expect(selectedVersion, 'ESV');
    });

    testWidgets('selecting a version dismisses the sheet',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(BibleVersionBottomSheet), findsOneWidget);

      // Select a version
      await tester.tap(find.text('King James Version'));
      await tester.pumpAndSettle();

      // Sheet should be dismissed
      expect(find.byType(BibleVersionBottomSheet), findsNothing);
    });

    testWidgets('selected version shows checkmark icon',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVersion: 'NIV',
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // NIV should have checkmark
      expect(find.byIcon(Icons.check), findsOneWidget);

      // The check icon should be in the same ListTile as NIV
      final nivTile = find.ancestor(
        of: find.text('New International Version'),
        matching: find.byType(ListTile),
      );
      final checkInNivTile = find.descendant(
        of: nivTile,
        matching: find.byIcon(Icons.check),
      );
      expect(checkInNivTile, findsOneWidget);
    });

    testWidgets('non-selected versions do not show checkmark',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVersion: 'NIV',
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // ESV should NOT have checkmark
      final esvTile = find.ancestor(
        of: find.text('English Standard Version'),
        matching: find.byType(ListTile),
      );
      final checkInEsvTile = find.descendant(
        of: esvTile,
        matching: find.byIcon(Icons.check),
      );
      expect(checkInEsvTile, findsNothing);
    });
  });

  group('BibleVersionBottomSheet - Sorting', () {
    testWidgets('versions are sorted alphabetically by name',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Find all ListTile widgets and extract their titles
      final listTiles = find.byType(ListTile);
      final titles = <String>[];

      for (final tile in tester.widgetList<ListTile>(listTiles)) {
        if (tile.title is Text) {
          titles.add((tile.title as Text).data ?? '');
        }
      }

      // Verify we got some titles
      expect(titles.length, greaterThanOrEqualTo(3));

      // Verify they are in alphabetical order
      final sortedTitles = List<String>.from(titles)
        ..sort((a, b) => removeDiacritics(a).compareTo(removeDiacritics(b)));
      expect(titles, orderedEquals(sortedTitles));
    });
  });

  group('BibleVersionBottomSheet - Version Display', () {
    testWidgets('displays version name as title and key as subtitle',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Version name should be displayed
      expect(find.text('King James Version'), findsOneWidget);
      // Version key should be displayed as subtitle
      expect(find.text('KJV'), findsOneWidget);

      // Verify they're in the same ListTile
      final kjvTile = find.ancestor(
        of: find.text('King James Version'),
        matching: find.byType(ListTile),
      );
      final keyInTile = find.descendant(
        of: kjvTile,
        matching: find.text('KJV'),
      );
      expect(keyInTile, findsOneWidget);
    });
  });

  group('BibleVersionBottomSheet - Edge Cases', () {
    testWidgets('handles null versions map gracefully',
        (tester) async {
      when(() => mockBibleService.versions).thenReturn(null);

      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should show empty state without crashing
      expect(find.text('Setting.speech.voice.noResults'), findsOneWidget);
    });

    testWidgets('handles empty versions map gracefully',
        (tester) async {
      when(() => mockBibleService.versions).thenReturn({});

      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should show empty state
      expect(find.text('Setting.speech.voice.noResults'), findsOneWidget);
    });

    testWidgets('initialVersion can be null',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVersion: null,
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // No checkmark should be visible
      expect(find.byIcon(Icons.check), findsNothing);
    });
  });

  group('BibleVersionBottomSheet - Language Integration', () {
    testWidgets('includes LanguageSelectionRow with dense styling',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVersionSelected: (_) {},
        onLanguagesChanged: (_, __) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should have two language dropdowns (from LanguageSelectionRow in dense mode)
      expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));

      // Should use dense mode labels
      expect(find.text('Verse.references'), findsOneWidget);
      expect(find.text('Verse.passages'), findsOneWidget);
    });
  });
}
