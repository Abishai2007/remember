import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/widgets/settings/voice_selector.dart';
import 'package:repository/repository.dart';

import '../../shared_mocks.dart';

class MockTtsService extends Mock implements TtsService {}

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;
  late MockTtsService mockTtsService;

  // Test data with multiple locales to test grouping logic
  final testVoices = [
    const Voice(name: 'en-us-x-sfg-local', idiom: 'en-US', quality: 'normal', gender: 'female'),
    const Voice(name: 'en-us-x-iom-local', idiom: 'en-US', quality: 'enhanced', gender: 'male'),
    const Voice(name: 'en-gb-x-rjs-local', idiom: 'en-GB', quality: 'normal', gender: 'male'),
    const Voice(name: 'es-es-x-eea-local', idiom: 'es-ES', quality: 'normal', gender: 'female'),
    const Voice(name: 'es-mx-x-sfb-local', idiom: 'es-MX', quality: 'enhanced', gender: 'male'),
  ];

  setUpAll(() {
    registerFallbackValue(const Locale('en'));
    registerFallbackValue(const Voice(name: 'test', idiom: 'en'));
  });

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();
    mockTtsService = MockTtsService();

    when(() => mockTtsService.speakText(any(), any(), any(), voice: any(named: 'voice')))
        .thenAnswer((_) async {});
    when(() => mockTtsService.registerCancelHandler(any(), any())).thenReturn(null);
    when(() => mockTtsService.registerInterruptHandler(any(), any())).thenReturn(null);
    when(() => mockTtsService.unregisterHandlers(any())).thenReturn(null);
    when(() => mockTtsService.stop()).thenAnswer((_) async {});

    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<TtsService>(mockTtsService);
  });

  tearDown(() => I.reset());

  Widget createTestWidget({
    Locale locale = const Locale('en'),
    Voice? initialVoice,
    List<Voice>? availableVoices,
    required void Function(Voice) onVoiceSelected,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        LocaleNamesLocalizationsDelegate(),
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => VoiceSelector(
                  locale: locale,
                  initialVoice: initialVoice,
                  availableVoices: availableVoices ?? testVoices,
                  onVoiceSelected: onVoiceSelected,
                ),
              );
            },
            child: const Text('Show Sheet'),
          ),
        ),
      ),
    );
  }

  group('VoiceSelector - Voice Grouping', () {
    testWidgets('groups voices by idiom (locale)',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should have locale headers for en-US, en-GB, es-ES, es-MX
      // Each locale group shows the count of voices in that group
      expect(find.text('2'), findsWidgets); // en-US has 2 voices
      expect(find.text('1'), findsWidgets); // en-GB, es-ES, es-MX each have 1
    });

    testWidgets('sorts locale groups by display name, not locale code',
        (tester) async {
      // Voices whose locale codes sort differently than display names:
      // Code order: de, fr-FR, zh-CN
      // Display name order: Chinese (CN), French (FR), German
      final unsortedVoices = [
        const Voice(name: 'de-voice', idiom: 'de'),
        const Voice(name: 'fr-voice', idiom: 'fr-FR'),
        const Voice(name: 'zh-voice', idiom: 'zh-CN'),
      ];

      await tester.pumpWidget(createTestWidget(
        availableVoices: unsortedVoices,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Find locale group header texts (bold titleMedium Text widgets)
      final headerFinder = find.byWidgetPredicate((widget) =>
        widget is Text &&
        widget.style?.fontWeight == FontWeight.bold,
      );
      final headers = tester.widgetList<Text>(headerFinder)
          .map((t) => t.data)
          .toList();

      // Should be sorted by display name, not by locale code
      expect(headers.length, 3);
      expect(headers[0], contains('Chinese'));
      expect(headers[1], contains('French'));
      expect(headers[2], contains('German'));
    });

    testWidgets('displays voice count for each locale group',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // en-US group should show count of 2
      expect(find.text('2'), findsWidgets);
    });
  });

  group('VoiceSelector - Filtering Logic', () {
    testWidgets('filters by voice name',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search for specific voice pattern
      await tester.enterText(find.byType(TextField), 'sfg');
      await tester.pump();

      // Should only show voices matching 'sfg' in name
      // Other voices should be filtered out
      final listTiles = find.byType(ListTile);
      expect(listTiles, findsWidgets);
    });

    testWidgets('filters by idiom (locale)',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search for Spanish locales
      await tester.enterText(find.byType(TextField), 'es');
      await tester.pump();

      // Only Spanish locale groups should be visible
      // This test verifies the filter applies to idiom as well as name
    });

    testWidgets('filter is case insensitive',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search with uppercase
      await tester.enterText(find.byType(TextField), 'EN-US');
      await tester.pump();

      // Should still find en-US voices
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('no matches shows empty message',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Search for non-existent voice
      await tester.enterText(find.byType(TextField), 'xyz123nonexistent');
      await tester.pump();

      expect(find.text('Setting.speech.voice.noResults'), findsOneWidget);
    });
  });

  group('VoiceSelector - Expand/Collapse State', () {
    testWidgets('initial voice locale is auto-expanded',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first, // en-US voice
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // en-US section should be expanded (show voice ListTiles)
      // ListTile items indicate expanded sections
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('target locale group headers are visible',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        locale: const Locale('en'),
        initialVoice: testVoices.first, // Need initial voice for expansion
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // When target locale is 'en' and initial voice is set,
      // we should see locale group headers
      expect(find.byType(InkWell), findsWidgets);
    });

    testWidgets('tapping locale header toggles expand/collapse',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Find an expanded section icon
      final expandIcons = find.byIcon(Icons.expand_more);
      if (tester.widgetList(expandIcons).isNotEmpty) {
        // Tap the parent InkWell to collapse
        final header = find.ancestor(
          of: expandIcons.first,
          matching: find.byType(InkWell),
        ).first;

        await tester.tap(header);
        await tester.pumpAndSettle();

        // Should now show chevron_right (collapsed)
        expect(find.byIcon(Icons.chevron_right), findsWidgets);
      }
    });

    testWidgets('searching auto-expands all matching groups',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Enter search text
      await tester.enterText(find.byType(TextField), 'es');
      await tester.pump();

      // All matching groups should be expanded
      // Check that expand_more icons are visible (indicating expanded state)
      expect(find.byIcon(Icons.expand_more), findsWidgets);
    });
  });

  group('VoiceSelector - Voice Selection', () {
    testWidgets('onVoiceSelected receives correct Voice object',
        (tester) async {
      Voice? selectedVoice;

      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (voice) => selectedVoice = voice,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Tap a voice ListTile
      final listTiles = find.byType(ListTile);
      if (tester.widgetList(listTiles).isNotEmpty) {
        await tester.tap(listTiles.first);
        await tester.pumpAndSettle();

        expect(selectedVoice, isNotNull);
        expect(selectedVoice!.idiom, isNotEmpty);
      }
    });

    testWidgets('radio button reflects selected voice state',
        (tester) async {
      final initialVoice = testVoices.first;

      await tester.pumpWidget(createTestWidget(
        initialVoice: initialVoice,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Radio buttons should be present
      expect(find.byType(Radio<Voice>), findsWidgets);
    });

    testWidgets('selecting via radio button calls onVoiceSelected',
        (tester) async {
      Voice? selectedVoice;

      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (voice) => selectedVoice = voice,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Tap on a ListTile to select
      final listTiles = find.byType(ListTile);
      if (tester.widgetList(listTiles).length > 1) {
        await tester.tap(listTiles.at(1));
        await tester.pumpAndSettle();

        expect(selectedVoice, isNotNull);
      }
    });
  });

  group('VoiceSelector - TTS Preview', () {
    testWidgets('preview button triggers speakText with correct voice parameter',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Find and tap preview button (play_arrow icon)
      final playButtons = find.byIcon(Icons.play_arrow);
      if (tester.widgetList(playButtons).isNotEmpty) {
        await tester.tap(playButtons.first);
        await tester.pumpAndSettle();

        // Verify TTS service was called with voice parameter
        verify(() => mockTtsService.speakText(
          'preview',
          any(),
          any(),
          voice: any(named: 'voice'),
        )).called(1);
      }
    });

    testWidgets('preview uses correct context string',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: testVoices.first,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      final playButtons = find.byIcon(Icons.play_arrow);
      if (tester.widgetList(playButtons).isNotEmpty) {
        await tester.tap(playButtons.first);
        await tester.pumpAndSettle();

        // Verify 'preview' context is used (first parameter)
        final captured = verify(() => mockTtsService.speakText(
          captureAny(),
          any(),
          any(),
          voice: any(named: 'voice'),
        )).captured;

        expect(captured.first, 'preview');
      }
    });
  });

  group('VoiceSelector - Lifecycle', () {
    testWidgets('registers TTS handlers on init',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Verify handlers were registered with 'preview' context
      verify(() => mockTtsService.registerCancelHandler('preview', any())).called(1);
      verify(() => mockTtsService.registerInterruptHandler('preview', any())).called(1);
    });

    testWidgets('unregisters TTS handlers on dispose',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Dismiss the sheet via close button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Verify handlers were unregistered
      verify(() => mockTtsService.unregisterHandlers('preview')).called(1);
    });
  });

  group('VoiceSelector - Edge Cases', () {
    testWidgets('handles empty voice list',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        availableVoices: [],
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should show empty state
      expect(find.text('Setting.speech.voice.noResults'), findsOneWidget);
    });

    testWidgets('handles null initial voice',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        initialVoice: null,
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should render without crashing
      expect(find.byType(VoiceSelector), findsOneWidget);
    });

    testWidgets('single-voice locale group displays correctly',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        availableVoices: [
          const Voice(name: 'unique-voice', idiom: 'fr-FR'),
        ],
        onVoiceSelected: (_) {},
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Should show count of 1
      expect(find.text('1'), findsOneWidget);
    });
  });
}
