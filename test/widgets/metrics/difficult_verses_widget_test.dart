import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/models/metrics/difficult_verse_item.dart';
import 'package:remem_me/widgets/metrics/difficult_verses_widget.dart';

class MockL10n extends Mock implements L10n {}

void main() {
  late MockL10n mockL10n;

  setUpAll(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);
    when(() => mockL10n.t8('Collection.metricsDifficultVerses')).thenReturn('Most difficult verses');
    when(() => mockL10n.t8('Collection.metricsDifficultVersesSubtitle')).thenReturn('Verses that need more practice');
  });

  tearDownAll(() {
    I.unregister<L10n>();
  });

  group('DifficultVersesWidget', () {
    testWidgets('renders with valid data', (WidgetTester tester) async {
      final verses = [
        const DifficultVerseItemV1(
          verseId: 1,
          reference: 'Romans 8:28',
          passagePreview: 'And we know that in all things God works for...',
          difficultyScore: 0.82,
        ),
        const DifficultVerseItemV1(
          verseId: 2,
          reference: 'John 3:16',
          passagePreview: 'For God so loved the world that he gave...',
          difficultyScore: 0.75,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DifficultVersesWidget(verses: verses),
          ),
        ),
      );

      // Verify widget renders without error
      expect(find.byType(DifficultVersesWidget), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);

      // Verify verse references are displayed
      expect(find.text('Romans 8:28'), findsOneWidget);
      expect(find.text('John 3:16'), findsOneWidget);

      // Verify difficulty scores are formatted as percentages
      expect(find.text('82%'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      // Verify rank numbers
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('limits display to top 5 items', (WidgetTester tester) async {
      final verses = List.generate(
        10,
        (index) => DifficultVerseItemV1(
          verseId: index,
          reference: 'Verse $index',
          passagePreview: 'Preview $index',
          difficultyScore: 0.5,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DifficultVersesWidget(verses: verses),
          ),
        ),
      );

      // Verify only top 5 are displayed (ranks 1-5)
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('6'), findsNothing); // Should not display

      // Verify only first 5 verses are shown
      expect(find.text('Verse 0'), findsOneWidget);
      expect(find.text('Verse 4'), findsOneWidget);
      expect(find.text('Verse 5'), findsNothing); // Should not display
    });

    testWidgets('handles empty list', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DifficultVersesWidget(verses: []),
          ),
        ),
      );

      // Verify widget renders without error
      expect(find.byType(DifficultVersesWidget), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
    });
  });
}
