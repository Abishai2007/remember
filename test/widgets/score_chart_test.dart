import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/widgets/score/score_chart.dart';

class MockL10n extends Mock implements L10n {}

void main() {
  late MockL10n mockL10n;

  setUpAll(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);
    when(() => mockL10n.t8(any())).thenReturn('Goal');
  });

  tearDownAll(() {
    I.unregister<L10n>();
  });

  group('ScoreChart', () {
    testWidgets('renders with empty data', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScoreChart(
              barGroups: [],
              titles: [],
              goalColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(ScoreChart), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
    });

    testWidgets('renders with bar data', (WidgetTester tester) async {
      final barGroups = [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: 10,
              color: Colors.blue,
            ),
          ],
        ),
        BarChartGroupData(
          x: 1,
          barRods: [
            BarChartRodData(
              toY: 20,
              color: Colors.red,
            ),
          ],
        ),
      ];

      final titles = ['Title 1', 'Title 2'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScoreChart(
              barGroups: barGroups,
              titles: titles,
              goalColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(ScoreChart), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Title 2'), findsOneWidget);
    });

    testWidgets('renders with label rotation', (WidgetTester tester) async {
      final barGroups = [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: 10,
              color: Colors.blue,
            ),
          ],
        ),
      ];

      final titles = ['Rotated Title'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScoreChart(
              barGroups: barGroups,
              titles: titles,
              labelRotation: 45,
              goalColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(ScoreChart), findsOneWidget);
      expect(find.byType(Transform), findsWidgets);
      expect(find.text('Rotated Title'), findsOneWidget);
    });

    testWidgets('renders with goal line', (WidgetTester tester) async {
      final barGroups = [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: 10,
              color: Colors.blue,
            ),
          ],
        ),
      ];

      final titles = ['Title'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScoreChart(
              barGroups: barGroups,
              titles: titles,
              goal: 15,
              goalColor: Colors.blue,
            ),
          ),
        ),
      );

      expect(find.byType(ScoreChart), findsOneWidget);

      // Pump a frame to allow the chart to build
      await tester.pump();

      // Verify the goal line is included in the BarChartData
      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.extraLinesData, isNotNull);
      expect(chart.data.extraLinesData.horizontalLines.length, 1);
      expect(chart.data.extraLinesData.horizontalLines[0].y, 15.0);
    });

    group('ScoreChart.fromScores', () {
      testWidgets('creates chart from data', (WidgetTester tester) async {
        // Create test data
        final testData = [
          {'name': 'Jan', 'score': 10},
          {'name': 'Feb', 'score': 20},
          {'name': 'Mar', 'score': 15},
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ScoreChart.fromScores<Map<String, dynamic>>(
                data: testData,
                domainFn: (item, _) => item['name'] as String,
                measureFn: (item, _) => item['score'] as int,
                colorFn: (_, __) => Colors.blue,
                shouldShowLabel: (_, __) => true,
                goal: 18,
                goalColor: Colors.blue,
              ),
            ),
          ),
        );

        expect(find.byType(ScoreChart), findsOneWidget);
        expect(find.byType(BarChart), findsOneWidget);

        // Check titles are rendered correctly
        expect(find.text('Jan'), findsOneWidget);
        expect(find.text('Feb'), findsOneWidget);
        expect(find.text('Mar'), findsOneWidget);

        // Verify the structure of the chart
        final chart = tester.widget<ScoreChart>(find.byType(ScoreChart));
        expect(chart.barGroups.length, 3);
        expect(chart.titles.length, 3);
        expect(chart.goal, 18);

        // Check bar heights
        expect(chart.barGroups[0].barRods[0].toY, 10.0);
        expect(chart.barGroups[1].barRods[0].toY, 20.0);
        expect(chart.barGroups[2].barRods[0].toY, 15.0);
      });

      testWidgets('handles empty data correctly', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ScoreChart.fromScores<Map<String, dynamic>>(
                data: [],
                domainFn: (item, _) => item['name'] as String,
                measureFn: (item, _) => item['score'] as int,
                colorFn: (_, __) => Colors.blue,
                shouldShowLabel: (_, __) => true,
                goalColor: Colors.blue,
              ),
            ),
          ),
        );

        expect(find.byType(ScoreChart), findsOneWidget);
        expect(find.byType(BarChart), findsOneWidget);

        final chart = tester.widget<ScoreChart>(find.byType(ScoreChart));
        expect(chart.barGroups.isEmpty, true);
        expect(chart.titles.isEmpty, true);
      });
    });

    testWidgets('asserts titles and barGroups length must match',
        (WidgetTester tester) async {
      expect(() => ScoreChart(
            barGroups: [BarChartGroupData(x: 0)],
            titles: [],
            goalColor: Colors.blue,
          ), throwsAssertionError);
    });

    testWidgets('tooltip shows correct value', (WidgetTester tester) async {
      final barGroups = [
        BarChartGroupData(
          x: 0,
          barRods: [
            BarChartRodData(
              toY: 10,
              color: Colors.blue,
            ),
          ],
          showingTooltipIndicators: [0],
        ),
      ];

      final titles = ['Title'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScoreChart(
              barGroups: barGroups,
              titles: titles,
              goalColor: Colors.blue,
            ),
          ),
        ),
      );

      // Verify the tooltip is showing
      await tester.pump(const Duration(milliseconds: 400)); // Allow animation to complete
      expect(find.text('10'), findsOneWidget);
    });
  });
}
