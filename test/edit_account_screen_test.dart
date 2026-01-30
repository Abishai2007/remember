import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/screens/edit_account_screen.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:repository/repository.dart';

import 'shared_mocks.dart';

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;
  late MockCurrentAccount mockCurrentAccount;

  setUpAll(() {
    registerFallbackValue(const Locale('en'));
  });

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();
    mockCurrentAccount = MockCurrentAccount();

    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<TextFocus>(TextFocus());
  });

  tearDown(() => I.reset());

  Widget createTestWidget({
    required Future<void> Function(BuildContext, AccountEntity) onSave,
  }) {
    final entity = AccountEntity(
      'Test Account',
      id: 1,
      modified: 1000,
      language: const Locale('en'),
      langRef: const Locale('en'),
    );

    return MaterialApp(
      localizationsDelegates: const [
        LocaleNamesLocalizationsDelegate(),
      ],
      supportedLocales: const [Locale('en')],
      home: EditAccountScreen(
        entity: entity,
        onSave: onSave,
      ),
    );
  }

  Widget createTestWidgetWithEntity({
    required Future<void> Function(BuildContext, AccountEntity) onSave,
    required AccountEntity entity,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        LocaleNamesLocalizationsDelegate(),
      ],
      supportedLocales: const [Locale('en')],
      home: EditAccountScreen(
        entity: entity,
        onSave: onSave,
      ),
    );
  }

  group('EditAccountScreen - language change effects', () {
    testWidgets('saving without language change does NOT nullify defaultSource',
        (tester) async {
      AccountEntity? savedEntity;
      final entity = AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        langRef: const Locale('en'),
        defaultSource: 'ESV',
      );

      await tester.pumpWidget(createTestWidgetWithEntity(
        entity: entity,
        onSave: (_, e) async {
          savedEntity = e;
        },
      ));
      await tester.pumpAndSettle();

      // Save without changing language
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      expect(savedEntity, isNotNull);
      expect(savedEntity!.defaultSource, 'ESV',
          reason: 'defaultSource should be preserved when language is unchanged');
    });

    testWidgets('changing language nullifies defaultSource on save',
        (tester) async {
      AccountEntity? savedEntity;
      final entity = AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        langRef: const Locale('en'),
        defaultSource: 'ESV',
      );

      await tester.pumpWidget(createTestWidgetWithEntity(
        entity: entity,
        onSave: (_, e) async {
          savedEntity = e;
        },
      ));
      await tester.pumpAndSettle();

      // Find the LanguageSelectionRow and invoke its onLanguageChanged callback
      // to simulate a language change without needing to interact with the dropdown UI
      final languageRow = tester.widget<LanguageSelectionRow>(
        find.byType(LanguageSelectionRow),
      );
      languageRow.onLanguageChanged('es');
      await tester.pumpAndSettle();

      // Save
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      expect(savedEntity, isNotNull);
      expect(savedEntity!.defaultSource, isNull,
          reason: 'defaultSource should be nullified when language changes');
    });

    testWidgets('LanguageSelectionRow renders with correct initial language values',
        (tester) async {
      final entity = AccountEntity(
        'Test Account',
        id: 1,
        modified: 1000,
        language: const Locale('en'),
        langRef: const Locale('en'),
      );

      await tester.pumpWidget(createTestWidgetWithEntity(
        entity: entity,
        onSave: (_, __) async {},
      ));
      await tester.pumpAndSettle();

      // Verify language dropdowns exist with correct keys
      expect(find.byKey(const ValueKey('langRef_en')), findsOneWidget);
      expect(find.byKey(const ValueKey('language_en')), findsOneWidget);
    });
  });

  group('EditAccountScreen - server error display for language fields', () {
    testWidgets('displays lang_ref server error after save',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onSave: (_, __) async {
          throw MessageException({
            'lang_ref': ['Invalid reference language'],
          });
        },
      ));
      await tester.pumpAndSettle();

      // Tap the save button
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Verify the error message is displayed
      expect(find.text('Invalid reference language'), findsOneWidget);
    });

    testWidgets('displays both lang_ref and language server errors after save',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onSave: (_, __) async {
          throw MessageException({
            'lang_ref': ['Bad ref lang'],
            'language': ['Bad language'],
          });
        },
      ));
      await tester.pumpAndSettle();

      // Tap the save button
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Verify both error messages are displayed (joined with \n in a single Text widget)
      expect(find.textContaining('Bad ref lang'), findsOneWidget);
      expect(find.textContaining('Bad language'), findsOneWidget);
    });
  });
}
