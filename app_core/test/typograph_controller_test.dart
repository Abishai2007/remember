import 'package:app_core/src/widgets/typography/typograph_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TypographController', () {
    late TypographController controller;
    late BuildContext mockContext;

    setUpAll(() async {
      // This is needed for initializing the testing framework
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    // We need to define a common function to set up the controller and get a BuildContext
    Widget buildTestWidget() {
      return MaterialApp(
        theme: ThemeData(
          brightness: Brightness.light,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 16.0, color: Colors.black),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              // Store the context for later use
              mockContext = context;
              return TextField(controller: controller);
            },
          ),
        ),
      );
    }

    // Helper method to inspect TextSpans for debugging
    void _debugPrintTextSpans(List<InlineSpan>? spans, {String indent = ''}) {
      if (spans == null) return;
      for (int i = 0; i < spans.length; i++) {
        final span = spans[i] as TextSpan;
        print('$indent[$i] Text: "${span.text}" Style: ${span.style}');
      }
    }

    setUp(() {
      // Create a fresh controller before each test
      controller = TypographController();
    });

    testWidgets('Regular text has no formatting', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Simple text with no formatting';

      // Act - Build the widget to get access to the BuildContext
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      // Debug print the spans to understand their structure
      _debugPrintTextSpans(textSpan.children);

      expect(textSpan.children?.length, 1);
      expect((textSpan.children?[0] as TextSpan).text, 'Simple text with no formatting');
      // In Flutter's TextField, FontWeight.w400 (normal) is the default and considered "no formatting"
      expect((textSpan.children?[0] as TextSpan).style?.fontWeight, equals(FontWeight.w400));
      expect((textSpan.children?[0] as TextSpan).style?.fontStyle, isNull);
      expect((textSpan.children?[0] as TextSpan).style?.decoration, isNull);
    });

    testWidgets('Bold formatting with asterisks', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Some *bold* text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      // Debug print the structure to understand the actual output
      _debugPrintTextSpans(textSpan.children);

      // Should result in 5 spans: "Some ", "*", "bold", "*", " text"
      expect(textSpan.children?.length, 5);
      expect((textSpan.children?[0] as TextSpan).text, 'Some ');
      expect((textSpan.children?[1] as TextSpan).text, '*');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[1] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[2] as TextSpan).text, 'bold');
      expect((textSpan.children?[2] as TextSpan).style?.fontWeight, FontWeight.bold);
      expect((textSpan.children?[3] as TextSpan).text, '*');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[3] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[4] as TextSpan).text, ' text');
    });

    testWidgets('Italic formatting with slashes', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Some #italic# text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Should result in 5 spans: "Some ", "#", "italic", "#", " text"
      expect(textSpan.children?.length, 5);
      expect((textSpan.children?[0] as TextSpan).text, 'Some ');
      expect((textSpan.children?[1] as TextSpan).text, '#');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[1] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[2] as TextSpan).text, 'italic');
      expect((textSpan.children?[2] as TextSpan).style?.fontStyle, FontStyle.italic);
      expect((textSpan.children?[3] as TextSpan).text, '#');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[3] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[4] as TextSpan).text, ' text');
    });

    testWidgets('Underline formatting with underscores', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Some _underlined_ text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Should result in 5 spans: "Some ", "_", "underlined", "_", " text"
      expect(textSpan.children?.length, 5);
      expect((textSpan.children?[0] as TextSpan).text, 'Some ');
      expect((textSpan.children?[1] as TextSpan).text, '_');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[1] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[2] as TextSpan).text, 'underlined');
      expect((textSpan.children?[2] as TextSpan).style?.decoration, TextDecoration.underline);
      expect((textSpan.children?[3] as TextSpan).text, '_');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[3] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[4] as TextSpan).text, ' text');
    });

    testWidgets('Strikethrough formatting with tildes', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Some ~strikethrough~ text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Should result in 5 spans: "Some ", "~", "strikethrough", "~", " text"
      expect(textSpan.children?.length, 5);
      expect((textSpan.children?[0] as TextSpan).text, 'Some ');
      expect((textSpan.children?[1] as TextSpan).text, '~');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[1] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[2] as TextSpan).text, 'strikethrough');
      expect((textSpan.children?[2] as TextSpan).style?.decoration, TextDecoration.lineThrough);
      expect((textSpan.children?[3] as TextSpan).text, '~');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[3] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[4] as TextSpan).text, ' text');
    });

    testWidgets('Small text with brackets', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Some [small] text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Should result in 5 spans: "Some ", "[", "small", "]", " text"
      expect(textSpan.children?.length, 5);
      expect((textSpan.children?[0] as TextSpan).text, 'Some ');
      expect((textSpan.children?[1] as TextSpan).text, '[');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[1] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[2] as TextSpan).text, 'small');
      expect((textSpan.children?[2] as TextSpan).style?.fontSize, lessThan(16.0));
      expect((textSpan.children?[3] as TextSpan).text, ']');
      // Check if the style is dimmed in some way (either different color or opacity)
      expect((textSpan.children?[3] as TextSpan).style?.color, isNot(equals((textSpan.children?[0] as TextSpan).style?.color)));
      expect((textSpan.children?[4] as TextSpan).text, ' text');
    });

    testWidgets('Escaping special characters with backslash', (WidgetTester tester) async {
      // Arrange
      controller.text = 'Use \\* to show asterisk, \\_underscores\\_, and \\[brackets\\]';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Print the text spans to help debug the test
      print('Number of spans: ${textSpan.children?.length}');
      for (int i = 0; i < (textSpan.children?.length ?? 0); i++) {
        final span = textSpan.children?[i] as TextSpan;
        print('[$i] Text: "${span.text}" Style: ${span.style}');
      }

      // Check if we have backslash characters with different styling from regular text
      bool hasBackslash = false;
      Color? regularTextColor;

      // Find a regular text color to compare against
      for (final child in textSpan.children ?? []) {
        final span = child as TextSpan;
        if (span.text != null && !span.text!.contains('\\') &&
            !span.text!.contains('*') && !span.text!.contains('_') &&
            !span.text!.contains('[') && !span.text!.contains(']')) {
          regularTextColor = span.style?.color;
          break;
        }
      }

      // Now check if backslashes are styled differently
      for (final child in textSpan.children ?? []) {
        final span = child as TextSpan;
        if (span.text == '\\') {
          hasBackslash = true;
          expect(span.style?.color, isNot(equals(regularTextColor)));
        }
      }

      expect(hasBackslash, isTrue, reason: 'Should contain backslash characters with special styling');
    });

    // Multiple formats in the same text
    testWidgets('Multiple formatting in the same text', (WidgetTester tester) async {
      // Arrange
      controller.text = 'This is *bold* and _underlined_ and #italic# text';

      // Act
      await tester.pumpWidget(buildTestWidget());

      // Assert
      final textSpan = controller.buildTextSpan(
        context: mockContext,
        withComposing: false,
      );

      _debugPrintTextSpans(textSpan.children);

      // Check for bold, italic, and underline formatting
      bool hasBold = false;
      bool hasUnderline = false;
      bool hasItalic = false;

      for (final child in textSpan.children ?? []) {
        final span = child as TextSpan;
        if (span.style?.fontWeight == FontWeight.bold) {
          hasBold = true;
        }
        if (span.style?.decoration == TextDecoration.underline) {
          hasUnderline = true;
        }
        if (span.style?.fontStyle == FontStyle.italic) {
          hasItalic = true;
        }
      }

      expect(hasBold, isTrue, reason: 'Text should contain bold formatting');
      expect(hasUnderline, isTrue, reason: 'Text should contain underline formatting');
      expect(hasItalic, isTrue, reason: 'Text should contain italic formatting');
    });
  });
}
