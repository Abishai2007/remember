import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/note_bottom_sheet.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../shared_mocks.dart';

class MockUrlLauncherPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {}

class MockVersesBloc extends Mock implements VersesBloc {}

void main() {
  late MockSettings mockSettings;
  late MockL10n mockL10n;
  late MockCurrentAccount mockCurrentAccount;
  late MockUrlLauncherPlatform mockUrlLauncher;
  late Verse testVerse;
  late Verse testVerseWithNote;

  setUpAll(() {
    registerFallbackValue(const LaunchOptions());
  });

  setUp(() {
    mockSettings = MockSettings();
    mockL10n = MockL10n();
    mockCurrentAccount = MockCurrentAccount();
    mockUrlLauncher = MockUrlLauncherPlatform();

    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<VersesBloc>(MockVersesBloc());
    I.registerSingleton<TextFocus>(TextFocus());

    // Set up URL launcher platform override
    UrlLauncherPlatform.instance = mockUrlLauncher;

    // Create test verses
    testVerse = Verse('John 3:16', 'For God so loved the world...');
    testVerseWithNote = Verse(
      'Romans 8:28',
      'And we know that in all things...',
      note: 'This is a test note with a link: https://example.com',
    );

    // Default URL launcher behavior
    when(() => mockUrlLauncher.canLaunch(any())).thenAnswer((_) async => true);
    when(() => mockUrlLauncher.launch(
          any(),
          useSafariVC: any(named: 'useSafariVC'),
          useWebView: any(named: 'useWebView'),
          enableJavaScript: any(named: 'enableJavaScript'),
          enableDomStorage: any(named: 'enableDomStorage'),
          universalLinksOnly: any(named: 'universalLinksOnly'),
          headers: any(named: 'headers'),
          webOnlyWindowName: any(named: 'webOnlyWindowName'),
        )).thenAnswer((_) async => true);
  });

  tearDown(() => I.reset());

  Widget createTestWidget({
    required Verse verse,
    void Function(Verse?)? onResult,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final result = await showModalBottomSheet<Verse>(
                context: context,
                isScrollControlled: true,
                isDismissible: true,
                enableDrag: false,
                builder: (context) => NoteBottomSheet(verse: verse),
              );
              onResult?.call(result);
            },
            child: const Text('Show Note Sheet'),
          ),
        ),
      ),
    );
  }

  group('NoteBottomSheet UI', () {
    testWidgets('starts in edit mode when no note exists', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should start in edit mode with TextField (not empty state view)
      expect(find.byType(TextField), findsOneWidget);
      // Verify save button (save icon) exists
      expect(find.byIcon(Icons.save_rounded), findsOneWidget);
    });

    testWidgets('displays existing note in view mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should display the note text via Typogram
      expect(find.byType(Typogram), findsOneWidget);
      expect(find.text('Note.empty'), findsNothing);
    });

    testWidgets('shows edit mode when note is empty', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should show TextField in edit mode
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('switches between view and edit modes', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Initially in view mode
      expect(find.byType(Typogram), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      // Tap edit button (edit icon)
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // Now in edit mode
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(Typogram), findsNothing);
    });

    testWidgets('displays formatted text with Typogram', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Verify Typogram is used for display
      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      expect(typogram.text, testVerseWithNote.note);
      expect(typogram.onLinkTap, isNotNull);
    });

    testWidgets('shows drag handle and header', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should have title
      expect(find.text('Note.title'), findsOneWidget);

      // Should have DraggableScrollableSheet
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    });

    testWidgets('displays header icon buttons in view mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Verify edit and close buttons exist in view mode (no save)
      expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.byIcon(Icons.save_rounded), findsNothing);
    });

    testWidgets('displays header icon buttons in edit mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should be in edit mode with save and close (cancel) buttons
      expect(find.byIcon(Icons.save_rounded), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.byIcon(Icons.edit_rounded), findsNothing);
    });
  });

  group('NoteBottomSheet Interactions', () {
    testWidgets('saves note and switches to view mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Enter text
      await tester.enterText(find.byType(TextField), 'New note content');
      await tester.pumpAndSettle();

      // Tap save button (save icon)
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Should switch to view mode with Typogram
      expect(find.byType(Typogram), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('cancels edit and restores original note', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Switch to edit mode
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // Modify text
      await tester.enterText(find.byType(TextField), 'Modified text');
      await tester.pumpAndSettle();

      // Cancel edit via close button (cancel uses close icon in edit mode)
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Should switch back to view mode with original note
      expect(find.byType(Typogram), findsOneWidget);
      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      expect(typogram.text, testVerseWithNote.note);
    });

    testWidgets('cancel button returns to view mode without saving', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Switch to edit mode
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // Modify text but don't save
      await tester.enterText(find.byType(TextField), 'Modified text');
      await tester.pumpAndSettle();

      // Cancel via close button in edit mode - should return to view mode without saving
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Should be back in view mode with original note
      expect(find.byType(Typogram), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      expect(typogram.text, testVerseWithNote.note);
    });

    testWidgets('closes and returns updated verse', (tester) async {
      Verse? resultVerse;

      await tester.pumpWidget(createTestWidget(
        verse: testVerse,
        onResult: (result) => resultVerse = result,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Enter note text
      await tester.enterText(find.byType(TextField), 'Updated note');
      await tester.pumpAndSettle();

      // Save
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Close via close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify result contains updated note
      expect(resultVerse, isNotNull);
      expect(resultVerse!.note, 'Updated note');
    });

    testWidgets('focuses text field when switching to edit', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Switch to edit mode
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // Allow focus request to process
      await tester.pump();

      // Verify TextField exists (focus is harder to test directly)
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('updates note text via TextField', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      const newText = 'Testing note input';
      await tester.enterText(find.byType(TextField), newText);
      await tester.pumpAndSettle();

      // Verify text was entered
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller!.text, newText);
    });

    testWidgets('applies TypographController formatting', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Verify TextField uses TypographController
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller, isA<TypographController>());
      expect(textField.contextMenuBuilder, isNotNull);
    });

    testWidgets('rejects note exceeding 10000 characters', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Enter text exceeding 10000 chars
      final longText = 'a' * 10001;
      await tester.enterText(find.byType(TextField), longText);
      await tester.pumpAndSettle();

      // Scroll save button back into view (header scrolled off with large text)
      await tester.scrollUntilVisible(
        find.byIcon(Icons.save_rounded),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Tap save
      await tester.tap(find.byIcon(Icons.save_rounded));
      await tester.pumpAndSettle();

      // Should remain in edit mode (validation failed)
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.save_rounded), findsOneWidget);
      // Validation error should be shown
      expect(find.text('Validator.maxLength'), findsOneWidget);
    });
  });

  group('NoteBottomSheet Dismissal Protection', () {
    testWidgets('cannot be dismissed via pop when in edit mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should be in edit mode (no note → auto edit)
      expect(find.byType(TextField), findsOneWidget);

      // Verify PopScope prevents dismissal
      final popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isFalse);
    });

    testWidgets('can be dismissed via pop when in view mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should be in view mode
      expect(find.byType(Typogram), findsOneWidget);

      // Verify PopScope allows dismissal
      final popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isTrue);
    });

    testWidgets('shouldCloseOnMinExtent is false in edit mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerse));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should be in edit mode (no note → auto edit)
      expect(find.byType(TextField), findsOneWidget);

      // Verify DraggableScrollableSheet prevents drag-close
      final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet));
      expect(sheet.shouldCloseOnMinExtent, isFalse);
    });

    testWidgets('shouldCloseOnMinExtent is true in view mode', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Should be in view mode
      expect(find.byType(Typogram), findsOneWidget);

      // Verify DraggableScrollableSheet allows drag-close
      final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet));
      expect(sheet.shouldCloseOnMinExtent, isTrue);
    });

    testWidgets('PopScope updates when switching between modes', (tester) async {
      await tester.pumpWidget(createTestWidget(verse: testVerseWithNote));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // In view mode → canPop should be true
      var popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isTrue);

      // Switch to edit mode
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      // In edit mode → canPop should be false
      popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isFalse);

      // Cancel edit
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Back to view mode → canPop should be true
      popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isTrue);
    });
  });

  group('NoteBottomSheet URL Security', () {
    testWidgets('blocks javascript: scheme URLs', (tester) async {
      final verseWithJsLink = Verse(
        'Test',
        'Test',
        note: 'Click here: javascript:alert("XSS")',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithJsLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      // Tap on the Typogram to trigger link (requires finding the link)
      // Since Typogram renders links, we need to simulate tapping
      final typogram = tester.widget<Typogram>(find.byType(Typogram));

      // Simulate link tap
      typogram.onLinkTap!('javascript:alert("XSS")');
      await tester.pumpAndSettle();

      // Should show error snackbar
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Note.linkCannotOpen'), findsOneWidget);

      // Verify launchUrl was NOT called
      verifyNever(() => mockUrlLauncher.launch(
            any(),
            useSafariVC: any(named: 'useSafariVC'),
            useWebView: any(named: 'useWebView'),
            enableJavaScript: any(named: 'enableJavaScript'),
            enableDomStorage: any(named: 'enableDomStorage'),
            universalLinksOnly: any(named: 'universalLinksOnly'),
            headers: any(named: 'headers'),
            webOnlyWindowName: any(named: 'webOnlyWindowName'),
          ));
    });

    testWidgets('blocks data: scheme URLs', (tester) async {
      final verseWithDataLink = Verse(
        'Test',
        'Test',
        note: 'Click: data:text/html,<script>alert("XSS")</script>',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithDataLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('data:text/html,<script>alert("XSS")</script>');
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      verifyNever(() => mockUrlLauncher.launch(
            any(),
            useSafariVC: any(named: 'useSafariVC'),
            useWebView: any(named: 'useWebView'),
            enableJavaScript: any(named: 'enableJavaScript'),
            enableDomStorage: any(named: 'enableDomStorage'),
            universalLinksOnly: any(named: 'universalLinksOnly'),
            headers: any(named: 'headers'),
            webOnlyWindowName: any(named: 'webOnlyWindowName'),
          ));
    });

    testWidgets('blocks file: scheme URLs', (tester) async {
      final verseWithFileLink = Verse(
        'Test',
        'Test',
        note: 'File: file:///etc/passwd',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithFileLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('file:///etc/passwd');
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      verifyNever(() => mockUrlLauncher.launch(
            any(),
            useSafariVC: any(named: 'useSafariVC'),
            useWebView: any(named: 'useWebView'),
            enableJavaScript: any(named: 'enableJavaScript'),
            enableDomStorage: any(named: 'enableDomStorage'),
            universalLinksOnly: any(named: 'universalLinksOnly'),
            headers: any(named: 'headers'),
            webOnlyWindowName: any(named: 'webOnlyWindowName'),
          ));
    });

    testWidgets('allows http: scheme URLs', (tester) async {
      final verseWithHttpLink = Verse(
        'Test',
        'Test',
        note: 'Link: http://example.com',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithHttpLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('http://example.com');
      await tester.pumpAndSettle();

      // Verify canLaunchUrl was called
      verify(() => mockUrlLauncher.canLaunch(any())).called(1);
    });

    testWidgets('allows https: scheme URLs', (tester) async {
      final verseWithHttpsLink = Verse(
        'Test',
        'Test',
        note: 'Link: https://example.com',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithHttpsLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('https://example.com');
      await tester.pumpAndSettle();

      verify(() => mockUrlLauncher.canLaunch(any())).called(1);
    });

    testWidgets('adds https:// prefix to URLs without scheme', (tester) async {
      final verseWithPlainLink = Verse(
        'Test',
        'Test',
        note: 'Visit: example.com',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithPlainLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('example.com');
      await tester.pumpAndSettle();

      // Should call canLaunch with https:// prefixed URL
      verify(() => mockUrlLauncher.canLaunch('https://example.com')).called(1);
    });

    testWidgets('shows error snackbar for invalid schemes', (tester) async {
      final verseWithVbsLink = Verse(
        'Test',
        'Test',
        note: 'Bad: vbscript:msgbox("hi")',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithVbsLink));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));
      typogram.onLinkTap!('vbscript:msgbox("hi")');
      await tester.pumpAndSettle();

      // Verify snackbar with error message
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Note.linkCannotOpen'), findsOneWidget);
    });

    testWidgets('does not call url_launcher for blocked schemes',
        (tester) async {
      final verseWithBadLinks = Verse(
        'Test',
        'Test',
        note: 'Bad links: javascript:alert(1) data:text/html,x file:///x',
      );

      await tester.pumpWidget(createTestWidget(verse: verseWithBadLinks));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show Note Sheet'));
      await tester.pumpAndSettle();

      final typogram = tester.widget<Typogram>(find.byType(Typogram));

      // Try each bad URL
      typogram.onLinkTap!('javascript:alert(1)');
      await tester.pumpAndSettle();

      typogram.onLinkTap!('data:text/html,x');
      await tester.pumpAndSettle();

      typogram.onLinkTap!('file:///x');
      await tester.pumpAndSettle();

      // Verify launchUrl was NEVER called for any of these
      verifyNever(() => mockUrlLauncher.launch(
            any(),
            useSafariVC: any(named: 'useSafariVC'),
            useWebView: any(named: 'useWebView'),
            enableJavaScript: any(named: 'enableJavaScript'),
            enableDomStorage: any(named: 'enableDomStorage'),
            universalLinksOnly: any(named: 'universalLinksOnly'),
            headers: any(named: 'headers'),
            webOnlyWindowName: any(named: 'webOnlyWindowName'),
          ));
    });
  });
}
