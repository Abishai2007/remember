import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/util/verse_util.dart';
import 'package:repository/repository.dart';

class MockL10n extends Mock implements L10n {}
class MockDateService extends Mock implements DateService {}
class MockCurrentAccount extends Mock implements CurrentAccount {}
class MockFilteredVerseBloc
    extends MockBloc<FilteredVersesEvent, FilteredVersesState>
    implements FilteredVersesBloc {}
class MockVerse extends Mock implements Verse {}
class MockAccount extends Mock implements Account {}

void main() {
  final today = DateService().today;
  final yesterday = today - 1;
  late MockFilteredVerseBloc filteredBloc;
  late MockVerse verse;

  setUpAll(() {
    // dependency injection
    final l10n = MockL10n();
    when(() => l10n.t8(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return key;
    });
    I.registerSingleton<L10n>(l10n);

    final account = MockAccount();
    when(() => account.orderDue).thenReturn(VerseOrder.ALPHABET);
    final currentAccount = MockCurrentAccount();
    when(() => currentAccount.id).thenReturn(1);
    when(() => currentAccount.topicPreferred).thenReturn(false);
    when(() => currentAccount.state).thenReturn(account);
    I.registerSingleton<CurrentAccount>(currentAccount);
  });

  setUp(() {
    // Create a mock instance
    if (I.isRegistered<FilteredVersesBloc>())
      I.unregister<FilteredVersesBloc>();
    filteredBloc = MockFilteredVerseBloc();
    verse = MockVerse();
    when(() => verse.reference).thenReturn('ref');
    when(() => verse.due).thenReturn(yesterday);

    // Stub the state stream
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
  });

  group('OrderedVersesDueBloc', () {
    blocTest(
      'emits on date change',
      build: () => OrderedVersesDueBloc(),
      expect: () => [
        isA<OrderInProgress>(),
        isA<OrderSuccess>().having(
          (state) => state.order,
          'order',
          equals(VerseOrder.ALPHABET)
        ),
        isA<OrderSuccess>().having(
          (state) => state.order,
          'order',
          equals(VerseOrder.ALPHABET)
        ),
      ],
    );

    blocTest<OrderedVersesDueBloc, OrderedVersesState>(
      'moves verse from Known to Due when date changes',
      setUp: () {
        // Create a verse that will move from Known to Due when date changes
        final verseInKnown = MockVerse();
        when(() => verseInKnown.reference).thenReturn('John 3:16');
        when(() => verseInKnown.due).thenReturn(today);

        // Set up a MockDateService that will return different dates
        final dateService = MockDateService();
        int callCount = 0;

        // Return yesterday on first call, today on second call
        when(() => dateService.today).thenAnswer((_) {
          if (callCount++ == 0) {
            return yesterday;
          } else {
            return today;
          }
        });

        // Register the mock date service
        if (I.isRegistered<DateService>())
          I.unregister<DateService>();
        I.registerSingleton<DateService>(dateService);

        // Override the existing filteredBloc setup for this specific test
        I.unregister<FilteredVersesBloc>();
        filteredBloc = MockFilteredVerseBloc();

        // Stub the filtered bloc to simulate date change
        whenListen(
          filteredBloc,
          Stream.fromIterable([
            // First state triggers filtering with yesterday's date
            FilteredVersesSuccess(
              [verseInKnown],
              reviewedTodayFilter: ReviewedTodayFilter(yesterday),
            ),
            // Second state triggers filtering with today's date
            FilteredVersesSuccess(
              [verseInKnown],
              reviewedTodayFilter: ReviewedTodayFilter(yesterday),
            ),
          ]),
          initialState: FilterInProgress(),
        );
        I.registerSingleton<FilteredVersesBloc>(filteredBloc);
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
