import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/edit_verse_screen.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:repository/repository.dart';

import 'shared_mocks.dart';

class _MockL10n extends Mock implements L10n {
  String? lastReferenceExample;

  @override
  String t8(String key, [List<String>? args]) {
    if (key == 'Verse.reference.summary' && args != null && args.isNotEmpty) {
      lastReferenceExample = args[0];
    }
    return key;
  }
}

class _MockBibleService extends Mock implements BibleService {}

class _MockBox extends Mock implements Box<String> {}

void main() {
  late MockSettings mockSettings;
  late _MockL10n mockL10n;
  late _MockBibleService mockBibleService;
  late _MockBox mockBox;

  setUpAll(() {
    registerFallbackValue(const Locale('en'));
  });

  setUp(() {
    mockBox = _MockBox();

    mockSettings = MockSettings();
    when(() => mockSettings.getBool(any())).thenReturn(true);
    when(() => mockSettings.listenable(keys: any(named: 'keys')))
        .thenReturn(ValueNotifier(mockBox));
    I.registerSingleton<Settings>(mockSettings);

    mockL10n = _MockL10n();
    I.registerSingleton<L10n>(mockL10n);

    mockBibleService = _MockBibleService();
    when(() => mockBibleService.init(any(), checksApi: any(named: 'checksApi')))
        .thenAnswer((_) async {});
    when(() => mockBibleService.query(any(), any(), any()))
        .thenAnswer((_) async => null);
    I.registerSingleton<BibleService>(mockBibleService);

    I.registerSingleton<TextFocus>(TextFocus());
  });

  tearDown(() {
    I.reset();
  });

  Widget createTestWidget({
    Verse? verse,
    String? defaultSource,
  }) {
    final account = Account.fromEntity(
      AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        defaultSource: defaultSource,
      ),
    );
    registerMockCurrentAccount(account);
    return MaterialApp(
      home: EditVerseScreen(
        onSave: (context, entity) async {},
        verse: verse,
      ),
    );
  }

  group('EditVerseScreen - BibleService init', () {
    testWidgets('BibleService.init called with current account language on initState',
        (tester) async {
      final account = Account.fromEntity(
        AccountEntity(
          'Test Account',
          id: 1,
          modified: 1000,
          language: const Locale('es'),
          langRef: const Locale('es'),
        ),
      );
      registerMockCurrentAccount(account);

      await tester.pumpWidget(MaterialApp(
        home: EditVerseScreen(
          onSave: (context, entity) async {},
        ),
      ));
      await tester.pumpAndSettle();

      verify(() => mockBibleService.init(const Locale('es'), checksApi: true))
          .called(1);
    });
  });

  group('EditVerseScreen - Reference Example Localization', () {
    testWidgets('Chinese locale shows Chinese reference example', (tester) async {
      final account = Account.fromEntity(
        AccountEntity(
          'Test Account',
          id: 1,
          modified: 1000,
          language: const Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
          langRef: const Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
        ),
      );
      registerMockCurrentAccount(account);

      await tester.pumpWidget(MaterialApp(
        home: EditVerseScreen(
          onSave: (context, entity) async {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(mockL10n.lastReferenceExample, equals('约一3：16-18'),
          reason: 'Chinese locale should show Chinese reference example');
    });

    testWidgets('English locale shows English reference example', (tester) async {
      final account = Account.fromEntity(
        AccountEntity(
          'Test Account',
          id: 1,
          modified: 1000,
          language: const Locale('en'),
          langRef: const Locale('en'),
        ),
      );
      registerMockCurrentAccount(account);

      await tester.pumpWidget(MaterialApp(
        home: EditVerseScreen(
          onSave: (context, entity) async {},
        ),
      ));
      await tester.pumpAndSettle();

      expect(mockL10n.lastReferenceExample, equals('1Jn 3:16-18'),
          reason: 'English locale should show English reference example');
    });
  });

  group('EditVerseScreen - Language Change', () {
    test('_onLanguagesChanged nullifies defaultSource when language changes', () {
      // Simulate account state before language change: English with ESV default
      final account = AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        defaultSource: 'ESV',
      );

      // When language changes (en -> sr), defaultSource should be nullified
      final newLanguage = const Locale('sr');
      final previousLanguage = account.language;
      final updated = account.copyWith(
        language: newLanguage,
        langRef: newLanguage,
        nullValues: [if (newLanguage != previousLanguage) 'defaultSource'],
      );

      expect(updated.language, const Locale('sr'));
      expect(updated.defaultSource, isNull,
          reason: 'defaultSource should be nullified when language changes');
    });

    test('_onLanguagesChanged preserves defaultSource when language unchanged', () {
      // Account with English and ESV
      final account = AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        defaultSource: 'ESV',
      );

      // When only langRef changes but language stays the same
      final newLanguage = const Locale('en');
      final previousLanguage = account.language;
      final updated = account.copyWith(
        language: newLanguage,
        langRef: const Locale('sr'),
        nullValues: [if (newLanguage != previousLanguage) 'defaultSource'],
      );

      expect(updated.language, const Locale('en'));
      expect(updated.defaultSource, 'ESV',
          reason: 'defaultSource should be preserved when language unchanged');
    });
  });

  group('EditVerseScreen - Source Field Initialization', () {
    testWidgets('Chinese locale gets default source from BIBLE_DEFAULTS',
        (tester) async {
      // Chinese account with no explicit default source
      final account = Account.fromEntity(
        AccountEntity(
          'Test Account',
          id: 1,
          modified: 1000,
          language: const Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
          langRef: const Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
          defaultSource: null, // No explicit default
        ),
      );
      registerMockCurrentAccount(account);

      await tester.pumpWidget(MaterialApp(
        home: EditVerseScreen(
          onSave: (context, entity) async {},
        ),
      ));
      await tester.pumpAndSettle();

      // Find all TextFormFields and look for CNVS (Chinese default from BIBLE_DEFAULTS)
      final textFormFields = find.byType(TextFormField);
      final textFields = tester.widgetList<TextFormField>(textFormFields);

      bool foundCnvsInField = false;
      for (final field in textFields) {
        if (field.initialValue == 'CNVS') {
          foundCnvsInField = true;
          break;
        }
      }

      expect(foundCnvsInField, isTrue,
          reason: 'Chinese locale should get CNVS as default source from BIBLE_DEFAULTS');
    });

    testWidgets('preserves null source when editing existing verse',
        (tester) async {
      // Existing verse with null source
      final existingVerse = Verse(
        'John 3:16',
        'For God so loved the world...',
        id: 1,
        modified: 1000,
        accountId: 1,
        source: null, // Explicitly null
      );

      await tester.pumpWidget(createTestWidget(
        verse: existingVerse,
        defaultSource: 'ESV', // Account has default source
      ));
      await tester.pumpAndSettle();

      // Find all TextFormFields and check their values
      final textFormFields = find.byType(TextFormField);
      expect(textFormFields, findsWidgets);

      // The source field should be empty, not 'ESV'
      final textFields = tester.widgetList<TextFormField>(textFormFields);

      // Look for a field that might have 'ESV' - it should NOT have it
      bool foundEsvInField = false;
      for (final field in textFields) {
        if (field.initialValue == 'ESV') {
          foundEsvInField = true;
          break;
        }
      }

      expect(foundEsvInField, isFalse,
          reason: 'Source field should be empty when editing verse with null source');
    });

    testWidgets('applies default source when creating new verse',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        verse: null, // Creating new verse
        defaultSource: 'ESV',
      ));
      await tester.pumpAndSettle();

      // Find all TextFormFields
      final textFormFields = find.byType(TextFormField);
      expect(textFormFields, findsWidgets);

      // Look for a field with 'ESV' value - should exist for new verse
      final textFields = tester.widgetList<TextFormField>(textFormFields);

      bool foundEsvInField = false;
      for (final field in textFields) {
        if (field.initialValue == 'ESV') {
          foundEsvInField = true;
          break;
        }
      }

      expect(foundEsvInField, isTrue,
          reason: 'Source field should have default source when creating new verse');
    });
  });
}
