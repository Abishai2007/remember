import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/metrics/metrics.dart';
import 'package:remem_me/widgets/metrics/metrics_bottom_sheet.dart';

class MockL10n extends Mock implements L10n {}

void main() {
  late MockL10n mockL10n;

  setUpAll(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);

    // Setup all required translations
    when(() => mockL10n.t8('Collection.metrics')).thenReturn('Collection metrics');
    when(() => mockL10n.t8('Collection.metricsParticipants', any())).thenAnswer((invocation) {
      final args = invocation.positionalArguments[1] as List<String>;
      return '${args[0]} participants';
    });
    when(() => mockL10n.t8('Collection.metricsPassages', any())).thenAnswer((invocation) {
      final args = invocation.positionalArguments[1] as List<String>;
      return '${args[0]} passages';
    });
    when(() => mockL10n.t8('Collection.metricsAvgWordsPerPassage', any())).thenAnswer((invocation) {
      final args = invocation.positionalArguments[1] as List<String>;
      return '${args[0]} words/passage';
    });
    when(() => mockL10n.t8('Collection.metricsNotAvailable')).thenReturn('No metrics available');
    when(() => mockL10n.t8('Collection.metricsProgress')).thenReturn('Collection progress');
    when(() => mockL10n.t8('Collection.metricsProgressSubtitle')).thenReturn('Percentage memorized by subscribers');
    when(() => mockL10n.t8('Collection.metricsWords')).thenReturn('words');
    when(() => mockL10n.t8('Collection.metricsStability')).thenReturn('Verse stability');
    when(() => mockL10n.t8('Collection.metricsStabilityMastered')).thenReturn('Mastered');
    when(() => mockL10n.t8('Collection.metricsStabilityInProgress')).thenReturn('In progress');
    when(() => mockL10n.t8('Collection.metricsStabilityNew')).thenReturn('New');
  });

  tearDownAll(() {
    I.unregister<L10n>();
  });

  group('MetricsBottomSheet - avgPassageWords calculation', () {
    testWidgets('calculates and displays avg passage words with valid metrics', (WidgetTester tester) async {
      // Setup: 1000 total words, 50 passages = 20 words/passage
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          progressV1: const ProgressMetricV1(
            percentage: 50.0,
            wordsMemorized: 500,
            totalWords: 1000,
          ),
          stabilityV1: const StabilityMetricV1(
            mastered: 20,
            inProgress: 20,
            pending: 10,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 10,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify passages count is displayed in header (50 passages)
      expect(find.textContaining('50 passages'), findsWidgets);

      // Verify avg words/passage is displayed (20.0 words/passage)
      expect(find.textContaining('20.0 words/passage'), findsOneWidget);
    });

    testWidgets('handles fractional avg passage words correctly', (WidgetTester tester) async {
      // Setup: 1000 words, 33 passages = ~30.3 words/passage
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          progressV1: const ProgressMetricV1(
            percentage: 50.0,
            wordsMemorized: 500,
            totalWords: 1000,
          ),
          stabilityV1: const StabilityMetricV1(
            mastered: 10,
            inProgress: 13,
            pending: 10,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 5,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify passages count is displayed (33 passages)
      expect(find.textContaining('33 passages'), findsWidgets);

      // Verify fractional avg words/passage is displayed (30.3 words/passage)
      expect(find.textContaining('30.3 words/passage'), findsOneWidget);
    });

    testWidgets('does not display avg passage words when passages is zero', (WidgetTester tester) async {
      // Setup: Division by zero scenario
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          progressV1: const ProgressMetricV1(
            percentage: 0.0,
            wordsMemorized: 0,
            totalWords: 1000,
          ),
          stabilityV1: const StabilityMetricV1(
            mastered: 0,
            inProgress: 0,
            pending: 0,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 5,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should not show avg words/passage when total passages is 0
      expect(find.textContaining('words/passage'), findsNothing);
    });

    testWidgets('does not display avg passage words when progress metric is missing', (WidgetTester tester) async {
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          // Only stability, no progress
          stabilityV1: const StabilityMetricV1(
            mastered: 20,
            inProgress: 20,
            pending: 10,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 5,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should not show avg words/passage when progress metric is missing
      expect(find.textContaining('words/passage'), findsNothing);
    });

    testWidgets('does not display avg passage words when stability metric is missing', (WidgetTester tester) async {
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          // Only progress, no stability
          progressV1: const ProgressMetricV1(
            percentage: 50.0,
            wordsMemorized: 500,
            totalWords: 1000,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 5,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should not show avg words/passage when stability metric is missing
      expect(find.textContaining('words/passage'), findsNothing);

      // Should not show passages count when stability metric is missing
      expect(find.textContaining('passages'), findsNothing);
    });

    testWidgets('handles null metrics gracefully', (WidgetTester tester) async {
      final metricsResponse = MetricsResponse(
        metrics: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 5,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show participants count but not passages or avg words
      expect(find.textContaining('participants'), findsOneWidget);
      expect(find.textContaining('passages'), findsNothing);
      expect(find.textContaining('words/passage'), findsNothing);

      // Should show "no metrics available" message
      expect(find.text('No metrics available'), findsOneWidget);
    });

    testWidgets('displays all subtitle parts when all metrics available', (WidgetTester tester) async {
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          progressV1: const ProgressMetricV1(
            percentage: 40.0,
            wordsMemorized: 800,
            totalWords: 2000,
          ),
          stabilityV1: const StabilityMetricV1(
            mastered: 50,
            inProgress: 30,
            pending: 20,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 15,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // All three parts should be visible
      expect(find.textContaining('participants'), findsOneWidget);
      expect(find.textContaining('100 passages'), findsWidgets); // Appears in header and progress widget
      expect(find.textContaining('20.0 words/passage'), findsOneWidget);

      // Verify bullet separators are present (rendered as Text widgets with '•')
      expect(find.text('•'), findsNWidgets(2)); // Two bullets separating three parts
    });
  });

  group('MetricsBottomSheet - widget rendering', () {
    testWidgets('renders basic structure correctly', (WidgetTester tester) async {
      final metricsResponse = MetricsResponse(
        metrics: CollectionMetrics(
          progressV1: const ProgressMetricV1(
            percentage: 50.0,
            wordsMemorized: 100,
            totalWords: 200,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MetricsBottomSheet(
              metricsResponse: metricsResponse,
              subscriberCount: 10,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify DraggableScrollableSheet is present
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);

      // Verify header is present
      expect(find.text('Collection metrics'), findsOneWidget);

      // Verify drag handle is present
      expect(find.byType(Container), findsWidgets);
    });
  });
}
