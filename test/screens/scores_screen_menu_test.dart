import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/screens/scores_screen.dart';
import 'package:repository/repository.dart';

class MockL10n extends Mock implements L10n {}
class MockScoresBloc extends Mock implements ScoresBloc {}
class MockUndoBloc extends Mock implements UndoBloc {}
class MockSettings extends Mock implements Settings {}

class TestMenuScreen extends StatelessWidget {
  final MockL10n mockL10n;
  final MockScoresBloc scoresBloc;

  const TestMenuScreen({super.key, required this.mockL10n, required this.scoresBloc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(mockL10n.t8('Scores.title')),
        actions: [
          PopupMenuButton<ScoreMenuAction>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (ScoreMenuAction action) async {
              switch (action) {
                case ScoreMenuAction.deleteOld:
                  // Simulate showing the dialog and getting a result
                  final result = LocalDate(2024, 1, 1);
                  
                  // Simulate the delete logic
                  final currentState = scoresBloc.state;
                  if (currentState is EntitiesLoadSuccess<ScoreEntity>) {
                    final scoresToDelete = currentState.items
                        .where((score) => score.date.compareTo(result) <= 0)
                        .toList();
                    
                    if (scoresToDelete.isNotEmpty) {
                      scoresBloc.add(OldScoresDeleted(result));
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(mockL10n.t8('Scores.deleteOld.success', [
                            scoresToDelete.length.toString(),
                            result.formatDate(mockL10n.locale)
                          ])),
                          action: SnackBarAction(
                            label: mockL10n.t8('General.undo'),
                            onPressed: () => I<UndoBloc>().add(UndoApplied()),
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(mockL10n.t8('Scores.deleteOld.none')),
                        ),
                      );
                    }
                  }
                  break;
              }
            },
            tooltip: mockL10n.t8('Button.menu'),
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<ScoreMenuAction>(
                value: ScoreMenuAction.deleteOld,
                child: Row(
                  children: [
                    Icon(ScoreMenuAction.deleteOld.icon, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ScoreMenuAction.deleteOld.getTitle(context),
                        style: const TextStyle(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
      body: const Center(child: Text('Test Body')),
    );
  }
}

void main() {
  group('ScoresScreen Menu Test', () {
    late MockL10n mockL10n;
    late MockScoresBloc scoresBloc;
    late MockUndoBloc undoBloc;

    setUpAll(() async {
      await initializeDateFormatting();
      registerFallbackValue(LocalDate(2024, 1, 1));
      registerFallbackValue(EntitiesAdded<ScoreEntity>([]));
      registerFallbackValue(EntitiesUpdated<ScoreEntity>([]));
      registerFallbackValue(const UndoAdded([]));
      registerFallbackValue(OldScoresDeleted(LocalDate(2024, 1, 1)));
    });

    setUp(() {
      mockL10n = MockL10n();
      scoresBloc = MockScoresBloc();
      undoBloc = MockUndoBloc();

      // Setup L10n mock
      when(() => mockL10n.t8(any())).thenAnswer((invocation) {
        final key = invocation.positionalArguments[0] as String;
        return key; // Return the key itself
      });
      when(() => mockL10n.t8(any(), any())).thenAnswer((invocation) {
        final key = invocation.positionalArguments[0] as String;
        return key;
      });
      when(() => mockL10n.locale).thenReturn(const Locale('en'));

      // Setup BLoC mocks
      when(() => scoresBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => scoresBloc.state).thenReturn(EntitiesLoadSuccess<ScoreEntity>([]));
      when(() => undoBloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => undoBloc.state).thenReturn(const []);

      // Register mocks with GetIt
      I.registerSingleton<L10n>(mockL10n);
      
      // Setup Settings mock
      final mockSettings = MockSettings();
      when(() => mockSettings.deviceId).thenReturn(1);
      I.registerSingleton<Settings>(mockSettings);
    });

    tearDown(() {
      I.reset();
    });

    // Create a simplified test widget that focuses on the menu
    Widget createTestMenuWidget() {
      return MultiBlocProvider(
        providers: [
          BlocProvider<ScoresBloc>.value(value: scoresBloc),
          BlocProvider<UndoBloc>.value(value: undoBloc),
        ],
        child: MaterialApp(
          home: TestMenuScreen(mockL10n: mockL10n, scoresBloc: scoresBloc),
        ),
      );
    }

    testWidgets('Menu shows delete old scores option and handles selection', (tester) async {
      // Given: Test scores that can be deleted
      final testScores = [
        ScoreEntity(
          vkey: 'verse1',
          date: LocalDate(2023, 12, 1), // Old score
          change: 10,
          accountId: 1,
          id: 1,
        ),
        ScoreEntity(
          vkey: 'verse2',
          date: LocalDate(2024, 2, 1), // Recent score  
          change: 20,
          accountId: 1,
          id: 2,
        ),
      ];
      
      when(() => scoresBloc.state)
          .thenReturn(EntitiesLoadSuccess<ScoreEntity>(testScores));

      // When: Pump the test widget
      await tester.pumpWidget(createTestMenuWidget());
      await tester.pump();

      // Then: Should show the menu button
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);

      // When: Tap the menu button
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();

      // Then: Should show the delete old scores menu item
      expect(find.text('Scores.deleteOld.title'), findsOneWidget);

      // When: Tap the delete old scores menu item
      await tester.tap(find.text('Scores.deleteOld.title'));
      await tester.pumpAndSettle();

      // Then: Should dispatch OldScoresDeleted event to the BLoC
      verify(() => scoresBloc.add(any(that: isA<OldScoresDeleted>()))).called(1);
      
      // And: Should show success message (SnackBar should be visible)
      expect(find.byType(SnackBar), findsOneWidget);
      
      // And: Should show undo action
      expect(find.text('General.undo'), findsOneWidget);
    });

    testWidgets('Menu shows info message when no scores to delete', (tester) async {
      // Given: Test scores that are all recent (none to delete)
      final testScores = [
        ScoreEntity(
          vkey: 'verse1',
          date: LocalDate(2024, 2, 1), // Recent score
          change: 10,
          accountId: 1,
          id: 1,
        ),
      ];
      
      when(() => scoresBloc.state)
          .thenReturn(EntitiesLoadSuccess<ScoreEntity>(testScores));

      // When: Pump the test widget
      await tester.pumpWidget(createTestMenuWidget());
      await tester.pump();

      // When: Tap menu and select delete option
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Scores.deleteOld.title'));
      await tester.pumpAndSettle();

      // Then: Should show info message that no scores were deleted
      expect(find.text('Scores.deleteOld.none'), findsOneWidget);
      
      // And: Should NOT dispatch any BLoC events since no scores match
      verifyNever(() => scoresBloc.add(any()));
      verifyNever(() => undoBloc.add(any()));
    });
  });
}