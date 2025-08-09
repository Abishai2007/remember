import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/dialogs/delete_old_scores_dialog.dart';

import '../shared_mocks.dart';

void main() {
  late MockSettings mockSettings;
  late MockDateService mockDateService;

  setUpAll(() async {
    await initializeDateFormatting();
    
    // Setup L10n mock
    final l10n = MockL10n();
    when(() => l10n.locale).thenReturn(const Locale('en'));
    I.registerSingleton<L10n>(l10n);
  });

  setUp(() {
    mockSettings = MockSettings();
    mockDateService = MockDateService();
    when(() => mockDateService.today).thenReturn(LocalDate.today());
    I.registerSingleton(mockSettings);
    I.registerSingleton<DateService>(mockDateService);
  });

  tearDown(() {
    if (I.isRegistered<MockSettings>()) {
      I.unregister<MockSettings>();
    }
    if (I.isRegistered<DateService>()) {
      I.unregister<DateService>();
    }
  });

  tearDownAll(() {
    I.reset();
  });

  Widget createTestWidget() {
    return MaterialApp(
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              await showDialog<LocalDate>(
                context: context,
                builder: (_) => const DeleteOldScoresDialog(),
              );
            },
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('DeleteOldScoresDialog', () {
    testWidgets('displays DateInput with default value of 49 days ago', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(DeleteOldScoresDialog), findsOneWidget);
      expect(find.byType(DateInput), findsOneWidget);
      
      final dateInput = tester.widget<DateInput>(find.byType(DateInput));
      final expectedDate = LocalDate.today() - 49;
      expect(dateInput.initialValue, expectedDate);
    });

    testWidgets('returns selected date on successful submission', (tester) async {
      LocalDate? result;
      
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDialog<LocalDate>(
                  context: context,
                  builder: (_) => const DeleteOldScoresDialog(),
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Submit with default date
      final textButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextButton),
      );
      await tester.tap(textButton);
      await tester.pumpAndSettle();

      // Dialog should close and return the date
      expect(find.byType(DeleteOldScoresDialog), findsNothing);
      expect(result, LocalDate.today() - 49);
    });

    testWidgets('dialog has proper structure and submit button', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify dialog structure
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
      expect(find.byType(DateInput), findsOneWidget);
      
      // Verify submit button exists
      final textButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextButton),
      );
      expect(textButton, findsOneWidget);
      
      // Verify the button text is uppercased
      final button = tester.widget<TextButton>(textButton);
      final buttonText = (button.child as Text).data;
      expect(buttonText, 'BUTTON.DELETE');
    });

    testWidgets('can select a different date using date picker', (tester) async {
      LocalDate? result;
      final defaultDate = LocalDate.today() - 49;

      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDialog<LocalDate>(
                  context: context,
                  builder: (_) => const DeleteOldScoresDialog(),
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Verify the default date is shown
      final dateInput = tester.widget<DateInput>(find.byType(DateInput));
      expect(dateInput.initialValue, defaultDate);

      // Open date picker by tapping the calendar icon
      final calendarIcon = find.descendant(
        of: find.byType(DateInput),
        matching: find.byIcon(Icons.calendar_today),
      );
      await tester.tap(calendarIcon);
      await tester.pumpAndSettle();

      // The date picker is now open
      // Select any day that's different from the default (let's pick day 10)
      await tester.tap(find.text('10').last);
      await tester.pumpAndSettle();
      
      // Confirm the date selection
      // Note: Because DateInput has onFieldSubmitted set to _saveAndPop,
      // selecting a date will automatically submit and close the dialog
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Dialog should have closed automatically after date selection
      expect(find.byType(DeleteOldScoresDialog), findsNothing);
      
      // Verify a date was returned and it's different from the default
      expect(result, isNotNull);
      expect(result, isNot(equals(defaultDate)));
      expect(result?.day, 10);
    });

    testWidgets('shows error if date is in the future', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Find the FormField state directly
      final formFieldState = tester.state<FormFieldState<LocalDate>>(
        find.byWidgetPredicate((widget) => widget is FormField<LocalDate>)
      );
      
      // Set the form field value to a future date
      final tomorrow = LocalDate.today() + 1;
      formFieldState.didChange(tomorrow);
      await tester.pump();

      // Try to submit which should trigger validation
      final textButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextButton),
      );
      await tester.tap(textButton);
      await tester.pumpAndSettle();

      // Should show the validation error using the L10n key
      expect(find.text('Validator.notAfter'), findsOneWidget);
    });
  });
}