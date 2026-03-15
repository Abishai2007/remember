import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

// Mock classes
class MockL10n extends Mock implements L10n {}
class MockDateService extends Mock implements DateService {}
class MockCurrentAccount extends Mock implements CurrentAccount {}
class MockFilteredVerseBloc
    extends MockBloc<FilteredVersesEvent, FilteredVersesState>
    implements FilteredVersesBloc {}
class MockVerse extends Mock implements Verse {}
class MockAccount extends Mock implements Account {}

void main() {
  late LocalDate today;
  late LocalDate yesterday;
  late MockFilteredVerseBloc filteredBloc;
  late MockVerse verse;

  // Initialize test data
  void initializeTestData() {
    today = DateService().today;
    yesterday = today - 1;
  }

  // Setup standard dependencies for all tests
  void setupCommonDependencies() {
    // Setup L10n
    final l10n = MockL10n();
    when(() => l10n.t8(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return key;
    });
    I.registerSingleton<L10n>(l10n);

    // Setup Current Account
    final account = MockAccount();
    when(() => account.orderDue).thenReturn(VerseOrder.ALPHABET_ASC);
    final currentAccount = MockCurrentAccount();
    when(() => currentAccount.id).thenReturn(1);
    when(() => currentAccount.topicPreferred).thenReturn(false);
    when(() => currentAccount.state).thenReturn(account);
    I.registerSingleton<CurrentAccount>(currentAccount);
  }

  // Setup standard FilteredVerseBloc for default test cases
  void setupStandardFilteredBloc() {
    if (I.isRegistered<FilteredVersesBloc>()) {
      I.unregister<FilteredVersesBloc>();
    }

    filteredBloc = MockFilteredVerseBloc();
    verse = MockVerse();
    when(() => verse.reference).thenReturn('ref');
    when(() => verse.due).thenReturn(yesterday);

    // Stub the state stream with standard events
    whenListen(
      filteredBloc,
      Stream.fromIterable([
        FilteredVersesSuccess(
          [verse],
          reviewedTodayFilter: ReviewedTodayFilter(yesterday),
        ),
        FilteredVersesSuccess(
          [verse],
          reviewedTodayFilter: ReviewedTodayFilter(today),
        ),
      ]),
      initialState: FilterInProgress(),
    );

    I.registerSingleton<FilteredVersesBloc>(filteredBloc);
  }

  // Setup DateService with sequenced dates
  MockDateService setupDateServiceWithSequence(List<LocalDate> dateSequence) {
    final dateService = MockDateService();
    int callCount = 0;

    when(() => dateService.today).thenAnswer((_) {
      final date = dateSequence[callCount < dateSequence.length ? callCount : dateSequence.length - 1];
      callCount++;
      return date;
    });

    if (I.isRegistered<DateService>()) {
      I.unregister<DateService>();
    }
    I.registerSingleton<DateService>(dateService);

    return dateService;
  }

  // Setup FilteredBloc for "moves verse from Known to Due" test
  void setupFilteredBlocForBoxTransitionTest(MockVerse verseInKnown) {
    if (I.isRegistered<FilteredVersesBloc>()) {
      I.unregister<FilteredVersesBloc>();
    }

    filteredBloc = MockFilteredVerseBloc();

    // Stub the filtered bloc to simulate date change
    whenListen(
      filteredBloc,
      Stream.fromIterable([
        // First state - yesterday date
        FilteredVersesSuccess(
          [verseInKnown],
          reviewedTodayFilter: ReviewedTodayFilter(yesterday),
        ),
        // Second state - today date
        FilteredVersesSuccess(
          [verseInKnown],
          reviewedTodayFilter: ReviewedTodayFilter(today),
        ),
      ]),
      initialState: FilterInProgress(),
    );

    I.registerSingleton<FilteredVersesBloc>(filteredBloc);
  }

  // Create a verse that is due on a specific date
  MockVerse createVerseWithDueDate(String reference, LocalDate dueDate) {
    final verse = MockVerse();
    when(() => verse.reference).thenReturn(reference);
    when(() => verse.due).thenReturn(dueDate);
    return verse;
  }

  // Test initialization
  setUpAll(() {
    initializeTestData();
    setupCommonDependencies();
  });

  setUp(() {
    setupStandardFilteredBloc();
  });

  group('OrderedVersesDueBloc', () {
    blocTest(
      'emits on date change',
      setUp: () {
        // For this test, we want a stable DateService that always returns the same date
        // This ensures the test behavior is predictable
        final dateService = MockDateService();
        when(() => dateService.today).thenReturn(today);

        if (I.isRegistered<DateService>()) {
          I.unregister<DateService>();
        }
        I.registerSingleton<DateService>(dateService);
      },
      build: () => OrderedVersesDueBloc(),
      expect: () => [
        isA<OrderInProgress>(),
        isA<OrderSuccess>().having(
          (state) => state.order,
          'order',
          equals(VerseOrder.ALPHABET_ASC)
        ),
        isA<OrderSuccess>().having(
          (state) => state.order,
          'order',
          equals(VerseOrder.ALPHABET_ASC)
        ),
      ],
    );

    blocTest<OrderedVersesDueBloc, OrderedVersesState>(
      'moves verse from Known to Due when date changes',
      setUp: () {
        // Create a verse that will move from Known to Due when date changes
        final verseInKnown = createVerseWithDueDate('John 3:16', today);

        // Setup DateService to return yesterday first, then today
        setupDateServiceWithSequence([yesterday, today]);

        // Setup FilteredBloc with the test verse
        setupFilteredBlocForBoxTransitionTest(verseInKnown);
      },
      build: () => OrderedVersesDueBloc(),
      skip: 1, // Skip the initial OrderInProgress state
      expect: () => [
        // First OrderSuccess state should have empty list (verse not in Due box yesterday)
        isA<OrderSuccess>().having(
          (state) => state.verses.length,
          'empty verse list',
          equals(0)
        ),
        // Second OrderSuccess state should have the verse (verse now in Due box today)
        isA<OrderSuccess>().having(
          (state) => state.verses.length,
          'has one verse',
          equals(1)
        ),
      ],
    );
  });
}
