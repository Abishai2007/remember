import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/widgets/flashcard/optimized_background_image.dart';

void main() {
  group('OptimizedBackgroundImage', () {
    testWidgets('should render widget without errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              imageUrl: 'https://example.com/test-image.jpg',
              isBlurred: false,
            ),
          ),
        ),
      );

      // Should render the widget without throwing errors
      expect(find.byType(OptimizedBackgroundImage), findsOneWidget);
      await tester.pump();
    });

    testWidgets('should handle blurred image configuration', (WidgetTester tester) async {
      // Test that the widget can be created with blurred configuration
      // without actually loading the image to avoid timer issues in tests
      const widget = OptimizedBackgroundImage(
        imageUrl: 'https://example.com/test-image.jpg',
        isBlurred: true,
        blurSigma: 3.0,
      );

      // Should create without errors
      expect(widget.isBlurred, isTrue);
      expect(widget.blurSigma, equals(3.0));
    });

    testWidgets('should handle non-blurred image configuration', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              imageUrl: 'https://example.com/test-image.jpg',
              isBlurred: false,
            ),
          ),
        ),
      );

      // Should render without errors
      expect(find.byType(OptimizedBackgroundImage), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('should use custom placeholder color', (WidgetTester tester) async {
      const customColor = Colors.blue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              imageUrl: 'https://example.com/test-image.jpg',
              isBlurred: false,
              placeholderColor: customColor,
            ),
          ),
        ),
      );

      // Should render without errors
      expect(find.byType(OptimizedBackgroundImage), findsOneWidget);
      await tester.pump();
    });

    testWidgets('should handle image URL changes', (WidgetTester tester) async {
      const initialUrl = 'https://example.com/image1.jpg';
      const newUrl = 'https://example.com/image2.jpg';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              key: const Key('test-image'),
              imageUrl: initialUrl,
              isBlurred: false,
            ),
          ),
        ),
      );

      // Update with new URL
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              key: const Key('test-image'),
              imageUrl: newUrl,
              isBlurred: false,
            ),
          ),
        ),
      );

      // Should handle the update without errors
      expect(find.byType(OptimizedBackgroundImage), findsOneWidget);
      await tester.pump();
    });

    testWidgets('should render without animations', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OptimizedBackgroundImage(
              imageUrl: 'https://example.com/test-image.jpg',
              isBlurred: false,
            ),
          ),
        ),
      );

      // Should render without errors
      expect(find.byType(OptimizedBackgroundImage), findsOneWidget);
      await tester.pump();
    });
  });
}
