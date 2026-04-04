import 'package:app_core/app_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/widgets/settings/review_schedule_configurator.dart';

class MockL10n extends Mock implements L10n {
  @override
  String t8(String key, [List<String>? args]) {
    if (args != null && args.isNotEmpty) {
      return key.replaceAll('#1', args[0]);
    }
    return key;
  }
}

void main() {
  setUp(() {
    if (I.isRegistered<L10n>()) I.unregister<L10n>();
    I.registerSingleton<L10n>(MockL10n());
  });

  tearDown(() => I.reset());

  Widget boilerplate({
    double frequency = 2.0,
    int limit = 128,
    FormFieldSetter<double>? onFrequencySaved,
    FormFieldSetter<int>? onLimitSaved,
    List<String>? frequencyErrors,
    List<String>? limitErrors,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Form(
            child: ReviewScheduleConfigurator(
              initialFrequency: frequency,
              initialLimit: limit,
              onFrequencySaved: onFrequencySaved ?? (_) {},
              onLimitSaved: onLimitSaved ?? (_) {},
              frequencyErrors: frequencyErrors,
              limitErrors: limitErrors,
            ),
          ),
        ),
      ),
    );
  }

  group('renders with initial values', () {
    testWidgets('frequency 2.0 shows normally label and text field value',
        (tester) async {
      await tester.pumpWidget(boilerplate());
      expect(find.textContaining('Frequency.normally'), findsOneWidget);
      // Value in the text field
      expect(find.widgetWithText(TextFormField, '2.00'), findsOneWidget);
    });

    testWidgets('frequency 1.25 shows veryOften label', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.25));
      expect(find.textContaining('Frequency.veryOften'), findsOneWidget);
    });

    testWidgets('frequency 3.0 shows veryRarely label', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 3.0));
      expect(find.textContaining('Frequency.veryRarely'), findsOneWidget);
    });

    testWidgets('limit shows value in text field', (tester) async {
      await tester.pumpWidget(boilerplate(limit: 128));
      expect(find.widgetWithText(TextFormField, '128'), findsOneWidget);
    });

    testWidgets('summary texts are shown', (tester) async {
      await tester.pumpWidget(boilerplate());
      expect(find.text('Account.reviewBase.summary'), findsOneWidget);
      expect(find.text('Account.reviewLimit.summary'), findsOneWidget);
    });
  });

  group('frequency label boundaries', () {
    testWidgets('1.35 maps to veryOften', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.35));
      expect(find.textContaining('Frequency.veryOften'), findsOneWidget);
    });

    testWidgets('1.40 maps to often', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.40));
      expect(find.textContaining('Frequency.often'), findsOneWidget);
    });

    testWidgets('1.65 maps to normally', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.65));
      expect(find.textContaining('Frequency.normally'), findsOneWidget);
    });

    testWidgets('2.25 maps to rarely', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.25));
      expect(find.textContaining('Frequency.rarely'), findsOneWidget);
    });

    testWidgets('2.75 maps to veryRarely', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.75));
      expect(find.textContaining('Frequency.veryRarely'), findsOneWidget);
    });
  });

  group('initial value clamping', () {
    testWidgets('frequency below min clamps to 1.25', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 0.5));
      expect(find.widgetWithText(TextFormField, '1.25'), findsOneWidget);
    });

    testWidgets('frequency above max clamps to 3.0', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 5.0));
      expect(find.widgetWithText(TextFormField, '3.00'), findsOneWidget);
    });

    testWidgets('frequency snaps to nearest 0.05', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.73));
      expect(find.widgetWithText(TextFormField, '1.75'), findsOneWidget);
    });

    testWidgets('limit below min clamps to 1', (tester) async {
      await tester.pumpWidget(boilerplate(limit: 0));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.data.barGroups.length, 1);
    });
  });

  group('chart rendering', () {
    testWidgets('only shows bars up to the limit', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0, limit: 10));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.data.barGroups.length, 5);
    });

    testWidgets('low limit shows fewer bars', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0, limit: 3));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.data.barGroups.length, 3);
    });

    testWidgets('low frequency with high limit shows more bars',
        (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 1.25, limit: 999));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.data.barGroups.length, 12);
    });

    testWidgets('uses sqrt scale when max interval exceeds 20',
        (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0, limit: 999));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      final bars = barChart.data.barGroups;
      final bar1 = bars[0].barRods[0].toY;
      final bar2 = bars[1].barRods[0].toY;
      expect(bar1, closeTo(1.0, 0.01));
      expect(bar2, greaterThan(bar1));
    });

    testWidgets('bars show tooltip indicators for labels', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0, limit: 128));
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      for (final group in barChart.data.barGroups) {
        expect(group.showingTooltipIndicators, [0]);
      }
    });

    testWidgets('axis labels are shown', (tester) async {
      await tester.pumpWidget(boilerplate());
      expect(find.text('Verse.level'), findsOneWidget);
      expect(find.text('Days.label'), findsOneWidget);
    });
  });

  group('text input', () {
    testWidgets('typing a limit value updates the chart', (tester) async {
      await tester.pumpWidget(boilerplate(limit: 128));

      // Find the limit text field (second TextFormField)
      final textFields = find.byType(TextFormField);
      expect(textFields, findsNWidgets(2));

      // Clear and type 365
      await tester.tap(textFields.last);
      await tester.pumpAndSettle();
      await tester.enterText(textFields.last, '365');
      await tester.pumpAndSettle();

      // Chart should reflect the new limit
      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      final lastBar = barChart.data.barGroups.last.barRods[0].toY;
      // With frequency 2.0, the last bar at limit 365 should cap at 365
      expect(lastBar, greaterThan(0));
    });

    testWidgets('typing a frequency value updates the label', (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0));
      expect(find.textContaining('Frequency.normally'), findsOneWidget);

      final textFields = find.byType(TextFormField);
      await tester.tap(textFields.first);
      await tester.pumpAndSettle();
      await tester.enterText(textFields.first, '1.30');
      await tester.pumpAndSettle();

      expect(find.textContaining('Frequency.veryOften'), findsOneWidget);
    });
  });

  group('slider interaction', () {
    testWidgets('dragging frequency slider updates text field',
        (tester) async {
      await tester.pumpWidget(boilerplate(frequency: 2.0));

      final sliders = find.byType(Slider);
      expect(sliders, findsNWidgets(2));

      await tester.drag(sliders.first, const Offset(-50, 0));
      await tester.pumpAndSettle();

      // Text field should no longer show 2.00
      expect(find.widgetWithText(TextFormField, '2.00'), findsNothing);
    });
  });

  group('form integration', () {
    testWidgets('onSaved callbacks fire with current values', (tester) async {
      double? savedFrequency;
      int? savedLimit;

      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: ReviewScheduleConfigurator(
              initialFrequency: 1.75,
              initialLimit: 64,
              onFrequencySaved: (v) => savedFrequency = v,
              onLimitSaved: (v) => savedLimit = v,
            ),
          ),
        ),
      ));

      formKey.currentState!.save();

      expect(savedFrequency, 1.75);
      expect(savedLimit, 64);
    });

    testWidgets('onSaved reflects text input changes', (tester) async {
      int? savedLimit;

      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: ReviewScheduleConfigurator(
              initialFrequency: 2.0,
              initialLimit: 128,
              onFrequencySaved: (_) {},
              onLimitSaved: (v) => savedLimit = v,
            ),
          ),
        ),
      ));

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.last, '365');
      await tester.pumpAndSettle();

      formKey.currentState!.save();
      expect(savedLimit, 365);
    });
  });

  group('error display', () {
    testWidgets('shows frequency error text', (tester) async {
      await tester.pumpWidget(boilerplate(
        frequencyErrors: ['Invalid frequency'],
      ));
      expect(find.text('Invalid frequency'), findsOneWidget);
    });

    testWidgets('shows limit error text', (tester) async {
      await tester.pumpWidget(boilerplate(
        limitErrors: ['Limit too high'],
      ));
      expect(find.text('Limit too high'), findsOneWidget);
    });
  });

  group('widget structure', () {
    testWidgets('renders two TextFormFields, two sliders, one chart',
        (tester) async {
      await tester.pumpWidget(boilerplate());
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(Slider), findsNWidgets(2));
      expect(find.byType(BarChart), findsOneWidget);
    });
  });
}
