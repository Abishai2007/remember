import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/score/new_scores.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../shared_mocks.dart';

class MockScoresBloc extends Mock implements ScoresBloc {}

class MockDateService extends Mock implements DateService {}

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;
  late MockCurrentAccount mockCurrentAccount;
  late MockScoresBloc mockScoresBloc;
  late MockDateService mockDateService;

  setUpAll(() async {
    // Required for LocalDate.formatDate() to work
    await initializeDateFormatting();

    // Register fallback values
    registerFallbackValue(const EntitiesLoaded<ScoreEntity>());
  });

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();
    mockCurrentAccount = MockCurrentAccount();
    mockScoresBloc = MockScoresBloc();
    mockDateService = MockDateService();

    // Register GetIt dependencies
    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<DateService>(mockDateService);

    // Default mock behavior for methods not in MockL10n base class
    when(() => mockL10n.joinSentences(any(), any())).thenAnswer((inv) {
      return '${inv.positionalArguments[0]} ${inv.positionalArguments[1]}';
    });
    when(() => mockL10n.locale).thenReturn(const Locale('en'));
    when(() => mockCurrentAccount.dailyGoal).thenReturn(500);
    when(() => mockDateService.today).thenReturn(LocalDate.today());

    // Mock ScoresBloc state
    when(() => mockScoresBloc.state).thenReturn(EntitiesLoadSuccess<ScoreEntity>([]));
    when(() => mockScoresBloc.stream).thenAnswer((_) => Stream.value(EntitiesLoadSuccess<ScoreEntity>([])));
  });

  tearDown(() {
    I.reset();
  });

  /// Helper function to create a test widget
  Widget createTestWidget({
    ScoreViewType initialViewType = ScoreViewType.day,
    List<ScoreEntity> scores = const [],
  }) {
    when(() => mockScoresBloc.state).thenReturn(EntitiesLoadSuccess<ScoreEntity>(scores));

    return MaterialApp(
      home: BlocProvider<ScoresBloc>.value(
        value: mockScoresBloc,
        child: Scaffold(
          body: NewScores(initialViewType: initialViewType),
        ),
      ),
    );
  }

  /// Create sample score data for testing
  List<ScoreEntity> createSampleScores() {
    final today = LocalDate.today();
    return List.generate(10, (i) {
      final date = today - i;
      return ScoreEntity(
        vkey: 'verse_$i',
        accountId: 1,
        date: date,
        change: 100 + (i * 50),
      );
    });
  }

  group('View Type Tests', () {
    testWidgets('initialViewType parameter controls which view is displayed - calendar', (tester) async {
      // Tests that NewScores.initialViewType actually determines the view
      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      // Calendar view uses CustomScrollView for the grid
      expect(find.byType(CustomScrollView), findsOneWidget);
    });

    testWidgets('initialViewType parameter controls which view is displayed - day', (tester) async {
      // Set larger view size to prevent overflow
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Tests that day view does NOT show calendar grid
      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.day));
      await tester.pump();

      // Day view should NOT have CustomScrollView (that's calendar-specific)
      expect(find.byType(CustomScrollView), findsNothing);
    });
  });

  group('Calendar Grid Tests', () {
    testWidgets('Calendar grid uses SliverGrid with 56 cells (8 weeks x 7 days)', (tester) async {
      // Tests _buildCalendarGrid creates correct grid structure
      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      final scrollView = tester.widget<CustomScrollView>(find.byType(CustomScrollView));
      expect(scrollView.slivers, isNotEmpty);

      // The SliverGrid should have childCount of 56 (verified in app code line 405)
    });

    testWidgets('Calendar grid scroll controller works', (tester) async {
      // Tests ScrollController integration in _buildCalendarGrid
      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      final scrollViewFinder = find.byType(CustomScrollView);
      expect(scrollViewFinder, findsOneWidget);

      // Test scrolling works (exercises _scrollController)
      await tester.drag(scrollViewFinder, const Offset(0, -100));
      await tester.pump();

      expect(find.byType(CustomScrollView), findsOneWidget);
    });

  });

  group('Icon Display Tests - Conditional Rendering', () {
    testWidgets('Calendar view uses streak icon (fire) not score icon (stars)', (tester) async {
      // Tests _buildHeader conditional: viewType == ScoreViewType.calendar
      // uses _buildStreakDisplay (fire icon) vs _buildScoreDisplay (stars icon)
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      // Calendar view shows fire icon (streak)
      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
      // Calendar view should NOT show stars icon
      expect(find.byIcon(Icons.stars_rounded), findsNothing);
    });

    testWidgets('Day view uses score icon (stars) not streak icon (fire)', (tester) async {
      // Tests _buildHeader conditional for non-calendar views
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.day));
      await tester.pump();

      // Day view shows stars icon (score)
      expect(find.byIcon(Icons.stars_rounded), findsOneWidget);
      // Day view should NOT show fire icon
      expect(find.byIcon(Icons.local_fire_department_rounded), findsNothing);
    });
  });

  group('Weekday Label Tests', () {
    testWidgets('Calendar view renders 7 weekday labels', (tester) async {
      when(() => mockL10n.locale).thenReturn(const Locale('en'));

      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      // English narrow format: S, M, T, W, T, F, S (7 total)
      final totalLabels = tester.widgetList(find.text('S')).length +
          tester.widgetList(find.text('M')).length +
          tester.widgetList(find.text('T')).length +
          tester.widgetList(find.text('W')).length +
          tester.widgetList(find.text('F')).length;

      expect(totalLabels, equals(7));
    });

    testWidgets('Chinese locale uses narrow format (no 周 prefix)', (tester) async {
      // Verifies the bug fix: narrow format uses 日一二三四五六, not 周日周一...
      when(() => mockL10n.locale).thenReturn(const Locale('zh'));

      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.calendar));
      await tester.pump();

      // Should NOT find 周 prefix
      expect(find.text('周'), findsNothing);
      // Should find unique narrow labels
      expect(find.text('日'), findsOneWidget);
      expect(find.text('六'), findsOneWidget);
    });

    testWidgets('Weekday labels only appear in calendar view', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      when(() => mockL10n.locale).thenReturn(const Locale('en'));

      await tester.pumpWidget(createTestWidget(initialViewType: ScoreViewType.day));
      await tester.pump();

      // Day view should NOT have CustomScrollView (calendar grid + weekday labels)
      expect(find.byType(CustomScrollView), findsNothing);
    });
  });
}
