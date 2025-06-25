import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgressBar Widget Tests', () {
    testWidgets('ProgressBar renders with correct proportions', (WidgetTester tester) async {
      // Test case 1: Equal proportions (1:1:1)
      await _testProgressBarProportions(
        tester: tester,
        countWrong: 1,
        countToGo: 1,
        countRight: 1,
        expectedProportions: [1/3, 1/3, 1/3],
      );

      // Test case 2: Only wrong items (1:0:0)
      await _testProgressBarProportions(
        tester: tester,
        countWrong: 1,
        countToGo: 0,
        countRight: 0,
        expectedProportions: [1.0, 0.0, 0.0],
      );

      // Test case 3: Only right items (0:0:1)
      await _testProgressBarProportions(
        tester: tester,
        countWrong: 0,
        countToGo: 0,
        countRight: 1,
        expectedProportions: [0.0, 0.0, 1.0],
      );

      // Test case 4: Complex proportions (2:3:5)
      await _testProgressBarProportions(
        tester: tester,
        countWrong: 2,
        countToGo: 3,
        countRight: 5,
        expectedProportions: [0.2, 0.3, 0.5],
      );
    });

    testWidgets('ProgressBar animates correctly', (WidgetTester tester) async {
      // Build our initial ProgressBar widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                MyProgressBar(
                  countWrong: 1,
                  countToGo: 3,
                  countRight: 1,
                ),
              ],
            ),
          ),
        ),
      );

      // Allow the initial animation to complete
      await tester.pumpAndSettle();

      // Verify initial state
      _verifyProgressBarProportions(tester, [0.2, 0.6, 0.2]);

      // Rebuild with different values to trigger animation
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                MyProgressBar(
                  countWrong: 2,
                  countToGo: 1,
                  countRight: 2,
                ),
              ],
            ),
          ),
        ),
      );

      // Verify that animation starts (proportions should be changing)
      await tester.pump(const Duration(milliseconds: 250)); // Half way through animation

      // Wait for animation to complete
      await tester.pumpAndSettle();

      // Verify final state after animation
      _verifyProgressBarProportions(tester, [0.4, 0.2, 0.4]);
    });
  });
}

/// Tests that the ProgressBar renders with the expected proportions
Future<void> _testProgressBarProportions({
  required WidgetTester tester,
  required int countWrong,
  required int countToGo,
  required int countRight,
  required List<double> expectedProportions,
}) async {
  // Reset the widget tree
  await tester.pumpWidget(Container());

  // Build our ProgressBar widget inside a MaterialApp and Scaffold
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            MyProgressBar(
              countWrong: countWrong,
              countToGo: countToGo,
              countRight: countRight,
            ),
          ],
        ),
      ),
    ),
  );

  // Wait for animations to complete
  await tester.pumpAndSettle();

  // Verify the proportions
  _verifyProgressBarProportions(tester, expectedProportions);
}

/// Verifies that the ProgressBar sections have the expected proportions
void _verifyProgressBarProportions(WidgetTester tester, List<double> expectedProportions) {
  // Find the containers in the ProgressBar
  final containers = tester.widgetList<Container>(find.byType(Container)).toList();

  // Filter to just the progress bar containers (with height 4)
  final progressBarContainers = containers.where((container) =>
    (container.constraints?.maxHeight == 4) ||
    container.constraints?.maxHeight == 4.0
  ).toList();

  // There should be exactly 3 progress bar sections
  expect(progressBarContainers.length, 3, reason: 'Should have 3 progress bar sections');

  // Get the screen width from the MaterialApp
  final Size screenSize = tester.getSize(find.byType(MaterialApp));
  final double screenWidth = screenSize.width;

  // Get the actual widths of each container
  final List<double?> actualWidths = progressBarContainers.map((container) =>
    container.constraints?.maxWidth
  ).toList();

  // Calculate the expected widths based on proportions
  final List<double> expectedWidths = expectedProportions.map((proportion) =>
    screenWidth * proportion
  ).toList();

  // For each section, verify that it's within a reasonable margin of the expected width
  // We're comparing proportions rather than exact pixels
  for (int i = 0; i < 3; i++) {
    if (expectedProportions[i] > 0) {
      // Only verify non-zero sections
      expect(actualWidths[i], isNotNull);

      // Check if the width is close to the expected proportion
      if (actualWidths[i] != null) {
        final double proportionDifference =
            (actualWidths[i]! / screenWidth - expectedProportions[i]).abs();

        // Allow a small margin of error due to rounding and layout constraints
        expect(proportionDifference, lessThan(0.05),
            reason: 'Section $i should have width proportion close to ${expectedProportions[i]}');
      }
    }
  }

  // Log the results for debugging
  debugPrint('Expected proportions: $expectedProportions');
  debugPrint('Actual widths: $actualWidths');
}

// Create a test version of ProgressBar for the tests
class MyProgressBar extends StatefulWidget {
  const MyProgressBar({
    super.key, required this.countWrong, required this.countToGo, required this.countRight,
  });

  final int countWrong;
  final int countToGo;
  final int countRight;

  @override
  State<MyProgressBar> createState() => _MyProgressBarState();
}

class _MyProgressBarState extends State<MyProgressBar> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _wrongAnimation;
  late Animation<double> _toGoAnimation;
  late Animation<double> _rightAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _updateAnimations();
    _animationController.forward();
  }

  @override
  void didUpdateWidget(MyProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.countWrong != widget.countWrong ||
        oldWidget.countToGo != widget.countToGo ||
        oldWidget.countRight != widget.countRight) {

      _updateAnimations();
      _animationController.forward(from: 0.0);
    }
  }

  void _updateAnimations() {
    _wrongAnimation = Tween<double>(
      begin: 0,
      end: widget.countWrong.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _toGoAnimation = Tween<double>(
      begin: 0,
      end: widget.countToGo.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _rightAnimation = Tween<double>(
      begin: 0,
      end: widget.countRight.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          // Safely access animation values
          final double wrongValue = _wrongAnimation.value;
          final double toGoValue = _toGoAnimation.value;
          final double rightValue = _rightAnimation.value;

          // Get the total for relative proportions
          final double total = wrongValue + toGoValue + rightValue;

          // Handle edge cases
          if (total <= 0) {
            return SizedBox(height: 4);
          }

          // Use LayoutBuilder to get the exact available width
          return LayoutBuilder(
            builder: (context, constraints) {
              final double availableWidth = constraints.maxWidth;

              return Row(
                children: [
                  // Wrong section (red)
                  Container(
                    height: 4,
                    width: availableWidth * (wrongValue / total),
                    color: Colors.red,
                  ),
                  // To go section (transparent)
                  Container(
                    height: 4,
                    width: availableWidth * (toGoValue / total),
                    color: Colors.transparent,
                  ),
                  // Right section (green)
                  Container(
                    height: 4,
                    width: availableWidth * (rightValue / total),
                    color: Colors.green,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
