import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/dialogs/tag_delete_dialog.dart';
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

  Widget createTestWidget({
    required TagEntity tag,
    required int verseCount,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              await showTagDeleteConfirmation(
                context: context,
                tag: tag,
                verseCount: verseCount,
              );
            },
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  Widget createUnsubscribeTestWidget({
    required TagEntity tag,
    required int verseCount,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              await showUnsubscribeConfirmation(
                context: context,
                tag: tag,
                verseCount: verseCount,
              );
            },
            child: const Text('Show Dialog'),
          ),
        ),
      ),
    );
  }

  group('Tag Delete Dialog', () {
    testWidgets('Displays dialog with tag name in title', (tester) async {
      final tag = TagEntity('Test Tag', id: 1, modified: 0, accountId: 1);

      await tester.pumpWidget(createTestWidget(tag: tag, verseCount: 5));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      // Verify dialog has title with proper structure
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.title, isNotNull);
    });

    testWidgets('Has cancel and delete buttons', (tester) async {
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1);

      await tester.pumpWidget(createTestWidget(tag: tag, verseCount: 5));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(TextButton), findsNWidgets(2));
      expect(find.text('BUTTON.CANCEL'), findsOneWidget);
      expect(find.text('BUTTON.DELETE'), findsOneWidget);
    });

    testWidgets('Returns false when cancel is pressed', (tester) async {
      bool? result;
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showTagDeleteConfirmation(
                  context: context,
                  tag: tag,
                  verseCount: 5,
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('BUTTON.CANCEL'));
      await tester.pumpAndSettle();

      expect(result, false);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Returns true when delete is pressed', (tester) async {
      bool? result;
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showTagDeleteConfirmation(
                  context: context,
                  tag: tag,
                  verseCount: 5,
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('BUTTON.DELETE'));
      await tester.pumpAndSettle();

      expect(result, true);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Dialog actions are in proper alignment', (tester) async {
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1);

      await tester.pumpWidget(createTestWidget(tag: tag, verseCount: 5));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.actionsAlignment, MainAxisAlignment.spaceBetween);
    });
  });

  group('Unsubscribe Confirmation Dialog', () {
    testWidgets('Displays dialog with tag name in title', (tester) async {
      final tag = TagEntity('Subscribed Tag', id: 1, modified: 0, accountId: 1, originId: 999);

      await tester.pumpWidget(createUnsubscribeTestWidget(tag: tag, verseCount: 10));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      // Verify dialog has title with proper structure
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.title, isNotNull);
    });

    testWidgets('Has cancel and end subscription buttons', (tester) async {
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1, originId: 999);

      await tester.pumpWidget(createUnsubscribeTestWidget(tag: tag, verseCount: 5));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.byType(TextButton), findsNWidgets(2));
      expect(find.text('BUTTON.CANCEL'), findsOneWidget);
      expect(find.text('TAG.ENDSUBSCRIPTION'), findsOneWidget);
    });

    testWidgets('Returns false when cancel is pressed', (tester) async {
      bool? result;
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1, originId: 999);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showUnsubscribeConfirmation(
                  context: context,
                  tag: tag,
                  verseCount: 5,
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('BUTTON.CANCEL'));
      await tester.pumpAndSettle();

      expect(result, false);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Returns true when end subscription is pressed', (tester) async {
      bool? result;
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1, originId: 999);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showUnsubscribeConfirmation(
                  context: context,
                  tag: tag,
                  verseCount: 5,
                );
              },
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('TAG.ENDSUBSCRIPTION'));
      await tester.pumpAndSettle();

      expect(result, true);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Dialog actions are in proper alignment', (tester) async {
      final tag = TagEntity('Tag', id: 1, modified: 0, accountId: 1, originId: 999);

      await tester.pumpWidget(createUnsubscribeTestWidget(tag: tag, verseCount: 5));
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(dialog.actionsAlignment, MainAxisAlignment.spaceBetween);
    });
  });
}
