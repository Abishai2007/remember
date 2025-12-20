import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/dialogs/auth_warning_dialog.dart';
import 'package:repository/repository.dart';

import '../shared_mocks.dart';

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();

    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
  });

  tearDown(() {
    I.reset();
  });

  Widget createTestWidget({required String message}) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              AuthWarningDialog(message: message).show(context);
            },
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('AuthWarningDialog', () {
    testWidgets('displays dialog with title and message', (tester) async {
      const testMessage = 'Your session has expired.';

      await tester.pumpWidget(createTestWidget(message: testMessage));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Dialog should be visible
      expect(find.byType(AlertDialog), findsOneWidget);

      // Title should be present (uses l10n key)
      expect(find.text('Dialog.authWarning.title'), findsOneWidget);

      // Message should be visible
      expect(find.text(testMessage), findsOneWidget);

      // Summary should be present
      expect(find.text('Dialog.authWarning.summary'), findsOneWidget);
    });

    testWidgets('displays export instructions with all steps', (tester) async {
      await tester.pumpWidget(createTestWidget(message: 'Access issue'));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Export instructions title
      expect(find.text('Dialog.authWarning.exportInstructions.title'),
          findsOneWidget);

      // All 5 steps should be present (numbered 1-5)
      expect(
          find.text('1. Dialog.authWarning.exportInstructions.step1'),
          findsOneWidget);
      expect(
          find.text('2. Dialog.authWarning.exportInstructions.step2'),
          findsOneWidget);
      expect(
          find.text('3. Dialog.authWarning.exportInstructions.step3'),
          findsOneWidget);
      expect(
          find.text('4. Dialog.authWarning.exportInstructions.step4'),
          findsOneWidget);
      expect(
          find.text('5. Dialog.authWarning.exportInstructions.step5'),
          findsOneWidget);

      // Repeat for accounts instruction
      expect(
          find.text('Dialog.authWarning.exportInstructions.repeatForAccounts'),
          findsOneWidget);
    });

    testWidgets('is dismissible by tapping outside', (tester) async {
      await tester.pumpWidget(createTestWidget(message: 'Access issue'));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Dialog should be visible
      expect(find.byType(AlertDialog), findsOneWidget);

      // Tap outside the dialog (on the barrier)
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Dialog should be dismissed
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('dialog content is scrollable', (tester) async {
      await tester.pumpWidget(createTestWidget(message: 'Access issue'));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Dialog content should be wrapped in SingleChildScrollView
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('displays different messages correctly', (tester) async {
      const expiredMessage = 'Your session has expired. Please log out.';

      await tester.pumpWidget(createTestWidget(message: expiredMessage));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text(expiredMessage), findsOneWidget);
    });

    testWidgets('has no action buttons (informational only)', (tester) async {
      await tester.pumpWidget(createTestWidget(message: 'Access issue'));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Should not have actions (no buttons in the dialog)
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.actions, isNull);
    });
  });
}
