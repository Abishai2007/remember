import 'package:app_core/src/widgets/typography/typogram.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Typogram', () {
    Widget buildTestWidget(String text, {TextStyle? style}) {
      return MaterialApp(
        theme: ThemeData(
          brightness: Brightness.light,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
          ),
          colorScheme: const ColorScheme.light(
            primary: Colors.blue,
          ),
        ),
        home: Scaffold(
          body: Center(
            child: Typogram(
              text: text,
              style: style,
            ),
          ),
        ),
      );
    }

    // Helper method to find text in a RichText widget
    Finder findRichText(String text, {bool exact = true}) {
      return find.byWidgetPredicate((widget) {
        if (widget is! RichText) return false;

        final span = widget.text;

        // Helper function to search for text in the TextSpan tree
        bool containsText(InlineSpan span, String searchText) {
          if (span is TextSpan) {
            if (exact && span.text == searchText) return true;
            if (!exact && span.text != null && span.text!.contains(searchText)) return true;

            if (span.children != null) {
              for (final child in span.children!) {
                if (containsText(child, searchText)) return true;
              }
            }
          }
          return false;
        }

        return containsText(span, text);
      });
    }

    // Helper method to verify if a RichText contains a specific style at a certain position
    Future<bool> hasStyleAt(WidgetTester tester, Matcher styleMatcher, String text) async {
      final richTextFinder = find.byType(RichText);
      expect(richTextFinder, findsWidgets);

      // Find the RichText that contains our specific text
      bool found = false;

      for (final richTextWidget in tester.widgetList<RichText>(richTextFinder)) {
        final textSpan = richTextWidget.text as TextSpan;

        // Recursively search for the text in the span tree
        bool searchText(TextSpan span, String searchFor) {
          if (span.text == searchFor) {
            expect(span.style, styleMatcher);
            return true;
          }

          if (span.children != null) {
            for (final child in span.children!) {
              if (child is TextSpan && searchText(child, searchFor)) {
                return true;
              }
            }
          }

          return false;
        }

        if (searchText(textSpan, text)) {
          found = true;
          break;
        }
      }

      return found;
    }

    testWidgets('renders plain text correctly', (WidgetTester tester) async {
      // Arrange
      const plainText = 'This is plain text';

      // Act
      await tester.pumpWidget(buildTestWidget(plainText));

      // Assert
      expect(findRichText(plainText), findsOneWidget);
    });

    testWidgets('renders bold text correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is *bold* text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final boldMatcher = predicate<TextStyle>((style) =>
        style.fontWeight == FontWeight.bold
      );

      expect(await hasStyleAt(tester, boldMatcher, 'bold'), isTrue);
    });

    testWidgets('renders italic text correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is #italic# text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final italicMatcher = predicate<TextStyle>((style) =>
        style.fontStyle == FontStyle.italic
      );

      expect(await hasStyleAt(tester, italicMatcher, 'italic'), isTrue);
    });

    testWidgets('renders underlined text correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is _underlined_ text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final underlineMatcher = predicate<TextStyle>((style) =>
        style.decoration == TextDecoration.underline
      );

      expect(await hasStyleAt(tester, underlineMatcher, 'underlined'), isTrue);
    });

    testWidgets('renders strikethrough text correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is ~strikethrough~ text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final strikethroughMatcher = predicate<TextStyle>((style) =>
        style.decoration == TextDecoration.lineThrough
      );

      expect(await hasStyleAt(tester, strikethroughMatcher, 'strikethrough'), isTrue);
    });

    testWidgets('renders small text correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is [small] text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final smallTextMatcher = predicate<TextStyle>((style) =>
        style.fontSize != null && style.fontSize! < 16.0
      );

      expect(await hasStyleAt(tester, smallTextMatcher, 'small'), isTrue);
    });

    testWidgets('renders nested formatting correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is *bold and _underlined_* text';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert - this is more challenging to test with our helper
      // Just verify the text renders without errors for now
      expect(find.byType(RichText), findsWidgets);
    });

    testWidgets('renders bullet points correctly', (WidgetTester tester) async {
      // Arrange
      const text = '- This is a bullet point\n with a continuation line';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      // Check for bullet character
      expect(find.text('•'), findsOneWidget);

      // Check for bullet content using our custom finder
      expect(findRichText('This is a bullet point'), findsOneWidget);

      // Check for continuation line (with preserved padding)
      expect(findRichText('with a continuation line'), findsOneWidget);
    });

    testWidgets('renders quote blocks correctly', (WidgetTester tester) async {
      // Arrange
      const text = '> This is a quote\n with a continuation line';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      // Find the Container with the quote bar
      expect(find.byType(Container), findsWidgets);

      // Check for quote content using our custom finder
      expect(findRichText('This is a quote'), findsOneWidget);

      // Check for continuation line
      expect(findRichText('with a continuation line'), findsOneWidget);
    });

    testWidgets('handles escaped special characters correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This has escaped \\*asterisks\\* and \\_underscores\\_';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      // The escaped characters should appear as regular text
      expect(findRichText('asterisks', exact: false), findsOneWidget);
      expect(findRichText('underscores', exact: false), findsOneWidget);
    });

    testWidgets('handles paragraph breaks correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'Paragraph 1\n\nParagraph 2';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      // Check for SizedBox that creates the paragraph spacing
      expect(find.byType(SizedBox), findsWidgets);

      // Check both paragraphs appear
      expect(findRichText('Paragraph 1'), findsOneWidget);
      expect(findRichText('Paragraph 2'), findsOneWidget);
    });

    testWidgets('respects provided style', (WidgetTester tester) async {
      // Arrange
      const text = 'Styled text';
      final customStyle = TextStyle(
        fontSize: 24.0,
        color: Colors.red,
        fontWeight: FontWeight.bold
      );

      // Act
      await tester.pumpWidget(buildTestWidget(text, style: customStyle));
      await tester.pump();

      // Assert
      final styleMatcher = predicate<TextStyle>((style) =>
        style.fontSize == 24.0 &&
        style.color == Colors.red &&
        style.fontWeight == FontWeight.bold
      );

      expect(await hasStyleAt(tester, styleMatcher, 'Styled text'), isTrue);
    });

    testWidgets('renders correctly in dark mode', (WidgetTester tester) async {
      // Arrange
      const text = 'Dark mode text';

      // Act - use a dark theme
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 16.0, color: Colors.white),
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Typogram(
                text: text,
              ),
            ),
          ),
        )
      );
      await tester.pump();

      // Assert - check it renders with our custom finder
      expect(findRichText('Dark mode text'), findsOneWidget);
    });

    testWidgets('link syntax renders as raw text when onLinkTap is null', (WidgetTester tester) async {
      // Arrange - default onLinkTap is null
      const text = 'Visit <https://example.com|click here> for info';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert - raw syntax should be visible as plain text
      expect(findRichText('<https://example.com', exact: false), findsOneWidget);
      expect(findRichText('click here>', exact: false), findsOneWidget);
    });

    testWidgets('link syntax renders as styled link when onLinkTap is provided', (WidgetTester tester) async {
      // Arrange
      const text = 'Visit <https://example.com|click here> for info';
      String? tappedUrl;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.light,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Typogram(
                text: text,
                onLinkTap: (url) => tappedUrl = url,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert - display text "click here" should be styled as a link
      // Link color comes from theme's tertiary color
      final theme = Theme.of(tester.element(find.byType(Typogram)));
      final linkColor = theme.colorScheme.tertiary;
      final linkMatcher = predicate<TextStyle>((style) =>
        style.color == linkColor &&
        style.decoration == TextDecoration.underline
      );

      expect(await hasStyleAt(tester, linkMatcher, 'click here'), isTrue);
      // Raw URL should NOT be visible
      expect(findRichText('<https://example.com', exact: false), findsNothing);
    });

    testWidgets('bare link renders as styled link when onLinkTap is provided', (WidgetTester tester) async {
      // Arrange
      const text = 'Visit <https://example.com> now';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.light,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Typogram(
                text: text,
                onLinkTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert - URL should be styled as a link
      // Link color comes from theme's tertiary color
      final theme = Theme.of(tester.element(find.byType(Typogram)));
      final linkColor = theme.colorScheme.tertiary;
      final linkMatcher = predicate<TextStyle>((style) =>
        style.color == linkColor &&
        style.decoration == TextDecoration.underline
      );

      expect(await hasStyleAt(tester, linkMatcher, 'https://example.com'), isTrue);
    });

    testWidgets('bare link renders as raw text when onLinkTap is null', (WidgetTester tester) async {
      // Arrange - default onLinkTap is null
      const text = 'Visit <https://example.com> now';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert - raw angle brackets should be visible as plain text
      expect(findRichText('<https://example.com>', exact: false), findsOneWidget);
    });

    testWidgets('link inside bold formatting inherits bold style', (WidgetTester tester) async {
      // Arrange
      const text = 'This is *<https://example.com|bold link>* text';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.light,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Typogram(
                text: text,
                onLinkTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert - link should have both bold weight AND link color/underline
      final theme = Theme.of(tester.element(find.byType(Typogram)));
      final linkColor = theme.colorScheme.tertiary;
      final boldLinkMatcher = predicate<TextStyle>((style) =>
        style.fontWeight == FontWeight.bold &&
        style.color == linkColor &&
        style.decoration == TextDecoration.underline
      );

      expect(await hasStyleAt(tester, boldLinkMatcher, 'bold link'), isTrue);
    });

    testWidgets('link inside italic formatting inherits italic style', (WidgetTester tester) async {
      // Arrange
      const text = 'This is #<https://example.com|italic link># text';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.light,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Typogram(
                text: text,
                onLinkTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert - link should have both italic style AND link color/underline
      final theme = Theme.of(tester.element(find.byType(Typogram)));
      final linkColor = theme.colorScheme.tertiary;
      final italicLinkMatcher = predicate<TextStyle>((style) =>
        style.fontStyle == FontStyle.italic &&
        style.color == linkColor &&
        style.decoration == TextDecoration.underline
      );

      expect(await hasStyleAt(tester, italicLinkMatcher, 'italic link'), isTrue);
    });

    testWidgets('renders bold text across line break correctly', (WidgetTester tester) async {
      // Arrange
      const text = 'This is *bold text that\nspans multiple lines* with proper formatting';

      // Act
      await tester.pumpWidget(buildTestWidget(text));
      await tester.pump();

      // Assert
      final boldMatcher = predicate<TextStyle>((style) =>
        style.fontWeight == FontWeight.bold
      );

      // Check if both parts of the bold text have the bold style
      expect(await hasStyleAt(tester, boldMatcher, 'bold text that'), isTrue);
      expect(await hasStyleAt(tester, boldMatcher, 'spans multiple lines'), isTrue);
    });
  });
}
