import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/metrics/stability_metric.dart';
import 'package:remem_me/widgets/metrics/stability_widget.dart';

class MockL10n extends Mock implements L10n {}

void main() {
  late MockL10n mockL10n;

  setUpAll(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);
    when(() => mockL10n.t8('Collection.metricsStability')).thenReturn('Verse stability');
    when(() => mockL10n.t8('Collection.metricsStabilityMastered')).thenReturn('Mastered');
    when(() => mockL10n.t8('Collection.metricsStabilityInProgress')).thenReturn('In progress');
    when(() => mockL10n.t8('Collection.metricsStabilityNew')).thenReturn('New');
  });

  tearDownAll(() {
    I.unregister<L10n>();
  });

  group('StabilityWidget', () {
    testWidgets('renders with valid data', (WidgetTester tester) async {
      const metric = StabilityMetricV1(
        mastered: 23,
        inProgress: 19,
        pending: 8,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StabilityWidget(metric: metric),
          ),
        ),
      );

      // Wait for animations to complete (800ms)
      await tester.pumpAndSettle();

      // Verify widget renders without error
      expect(find.byType(StabilityWidget), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);

      // Verify counts are displayed
      expect(find.text('23 (46%)'), findsOneWidget);
      expect(find.text('19 (38%)'), findsOneWidget);
      expect(find.text('8 (16%)'), findsOneWidget);
    });

    testWidgets('calculates percentages correctly', (WidgetTester tester) async {
      const metric = StabilityMetricV1(
        mastered: 50,
        inProgress: 30,
        pending: 20,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StabilityWidget(metric: metric),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();

      // Total = 100, so percentages should be exact
      expect(find.text('50 (50%)'), findsOneWidget);
      expect(find.text('30 (30%)'), findsOneWidget);
      expect(find.text('20 (20%)'), findsOneWidget);
    });

    testWidgets('displays stacked horizontal bar', (WidgetTester tester) async {
      const metric = StabilityMetricV1(
        mastered: 10,
        inProgress: 10,
        pending: 10,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StabilityWidget(metric: metric),
          ),
        ),
      );

      // Wait for animations to complete
      await tester.pumpAndSettle();

      // Verify the stacked bar container uses Stack with Positioned widgets
      expect(find.byType(Stack), findsWidgets);
      expect(find.byType(Positioned), findsWidgets); // Positioned widgets for bar segments
    });
  });
}
