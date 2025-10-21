import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/metrics/activity_metric.dart';
import 'package:remem_me/widgets/metrics/activity_widget.dart';

class MockL10n extends Mock implements L10n {}

void main() {
  late MockL10n mockL10n;

  setUpAll(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);
    when(() => mockL10n.t8('Collection.metricsActivity')).thenReturn('Group activity');
    when(() => mockL10n.t8('Collection.metricsActivitySubtitle')).thenReturn('Last #1 days');
    when(() => mockL10n.t8('Collection.metricsActivityAvgWords')).thenReturn('Avg. daily words');
    when(() => mockL10n.t8('Collection.metricsActivityParticipation')).thenReturn('Participation rate');
  });

  tearDownAll(() {
    I.unregister<L10n>();
  });

  group('ActivityWidget', () {
    testWidgets('renders with valid data', (WidgetTester tester) async {
      const metric = ActivityMetricV1(
        avgDailyWords: 3250,
        participationRate: 0.685,
        periodDays: 7,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ActivityWidget(metric: metric),
          ),
        ),
      );

      // Verify widget renders without error
      expect(find.byType(ActivityWidget), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);

      // Verify avg daily words is formatted with thousand separator
      expect(find.text('3,250'), findsOneWidget);

      // Verify participation rate is shown as percentage
      expect(find.text('68.5%'), findsOneWidget);
    });

    testWidgets('formats large numbers correctly', (WidgetTester tester) async {
      const metric = ActivityMetricV1(
        avgDailyWords: 12345,
        participationRate: 0.999,
        periodDays: 30,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ActivityWidget(metric: metric),
          ),
        ),
      );

      // Verify number formatting with thousand separator
      expect(find.text('12,345'), findsOneWidget);
      expect(find.text('99.9%'), findsOneWidget);
    });

    testWidgets('displays 2-column grid layout', (WidgetTester tester) async {
      const metric = ActivityMetricV1(
        avgDailyWords: 1000,
        participationRate: 0.5,
        periodDays: 7,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ActivityWidget(metric: metric),
          ),
        ),
      );

      // Verify Row for 2-column layout exists
      expect(find.byType(Row), findsWidgets);

      // Verify both stat containers are present
      expect(find.byType(Container), findsWidgets);

      // Verify icons are displayed
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
      expect(find.byIcon(Icons.people), findsOneWidget);
    });

    testWidgets('handles zero participation rate', (WidgetTester tester) async {
      const metric = ActivityMetricV1(
        avgDailyWords: 0,
        participationRate: 0.0,
        periodDays: 7,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ActivityWidget(metric: metric),
          ),
        ),
      );

      // Verify widget renders without error
      expect(find.byType(ActivityWidget), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('0.0%'), findsOneWidget);
    });
  });
}
