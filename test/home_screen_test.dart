import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/home_screen.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockSettings extends Mock implements Settings {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockTabBloc extends Mock implements TabBloc {}

class MockAccountsBloc extends Mock implements AccountsBloc {}
class MockUndoBloc extends Mock implements UndoBloc {}

class MockFilteredVersesBloc extends Mock implements FilteredVersesBloc {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}

void main() {
  group('HomeScreen', () {
    setUpAll(() {
      final settings = MockSettings();
      final currentAccount = MockCurrentAccount();
      final nav = MockNavigationCubit();
      final accountsBloc = MockAccountsBloc();
      final undoBloc = MockUndoBloc();
      final tabBloc = MockTabBloc();
      final filteredVersesBloc = MockFilteredVersesBloc();
      final versesNewBloc = MockOrderedVersesNewBloc();
      final versesDueBloc = MockOrderedVersesDueBloc();
      final versesKnownBloc = MockOrderedVersesKnownBloc();
      final versesAllBloc = MockOrderedVersesAllBloc();
      di.registerSingleton<Settings>(settings);
      di.registerSingleton<CurrentAccount>(currentAccount);
      di.registerSingleton<NavigationCubit>(nav);
      di.registerSingleton<AccountsBloc>(accountsBloc);
      di.registerSingleton<TabBloc>(tabBloc);
      di.registerSingleton<FilteredVersesBloc>(filteredVersesBloc);
      di.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
      di.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
      di.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
      di.registerSingleton<OrderedVersesAllBloc>(versesAllBloc);
      di.registerSingleton<UndoBloc>(undoBloc);
      when(() => settings.deviceId).thenReturn(0);
      when(() => currentAccount.state)
          .thenReturn(Account.fromEntity(AccountEntity('test', id: 1)));
      when(() => nav.stream).thenAnswer((_) => NeverStream());
      when(() => nav.appStateStream).thenAnswer((_) => NeverStream());
      when(() => accountsBloc.stream).thenAnswer((_) => Stream.fromIterable([
            EntitiesLoadSuccess<AccountEntity>([AccountEntity('test', id: 1)]),
          ]));
      when(() => accountsBloc.state).thenReturn(
          EntitiesLoadSuccess<AccountEntity>([AccountEntity('test', id: 1)]));
      when(() => undoBloc.stream).thenAnswer((_) => NeverStream());
      when(() => tabBloc.state)
          .thenReturn(const TabState(true, VerseBox.KNOWN));
      when(() => tabBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const TabState(true, VerseBox.KNOWN),
          ]));

      when(() => filteredVersesBloc.state).thenReturn(FilterInProgress());
      when(() => filteredVersesBloc.stream)
          .thenAnswer((_) => Stream.fromIterable([
                FilteredVersesSuccess(
                  _testVerses(),
                  date: DateService().today,
                  activeFilter: VisibilityFilter(),
                ),
              ]));
      when(() => versesNewBloc.state).thenReturn(OrderInProgress());
      when(() => versesNewBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
      when(() => versesDueBloc.state).thenReturn(OrderInProgress());
      when(() => versesDueBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET, _testVerses()),
          ]));
      when(() => versesKnownBloc.state).thenReturn(OrderInProgress());
      when(() => versesKnownBloc.stream).thenAnswer((_) => Stream.fromIterable([
            const OrderSuccess(VerseOrder.ALPHABET, []),
          ]));
      when(() => versesAllBloc.state).thenReturn(OrderInProgress());
      when(() => versesAllBloc.stream).thenAnswer((_) => Stream.fromIterable([
            OrderSuccess(VerseOrder.ALPHABET, _testVerses()),
          ]));
    });

    testWidgets('HomeScreen has a title', (tester) async {
      // Create the widget by telling the tester to build it.
      await tester.pumpWidget(_boilerplate(const HomeScreen(true)));
      await tester.pumpAndSettle();
      final titleFinder = find.text('test');
      final tabBarView = find.byKey(const ValueKey('tabBarView'));
      expect(titleFinder, findsOneWidget);
      expect(tabBarView, findsOneWidget);
    });
  });
}

List<Verse> _testVerses() => [
      Verse(
        'ref3',
        'pas3',
        id: 3,
        modified: 0,
        accountId: 1,
      ),
      Verse(
        'ref1',
        'pas1',
        id: 1,
        modified: 0,
        accountId: 1,
        tags: {1: 'tag1'},
      ),
      Verse(
        'ref2',
        'pas2',
        id: 2,
        modified: 0,
        accountId: 1,
        tags: {2: 'tag2'},
      ),
    ];

Widget _boilerplate(Widget child) => MultiBlocProvider(
        providers: [
          BlocProvider<AccountsBloc>.value(value: di<AccountsBloc>()),
          BlocProvider<UndoBloc>.value(value: di<UndoBloc>()),
          BlocProvider<FilteredVersesBloc>.value(
              value: di<FilteredVersesBloc>()),
        ],
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Localizations(
            locale: const Locale('en', 'us'),
            delegates: const <LocalizationsDelegate<dynamic>>[
              L10n.delegate,
              LocaleNamesLocalizationsDelegate(),
              DefaultWidgetsLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
            ],
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (context) {
                      return child;
                    },
                  ),
                ],
              ),
            ),
          ),
        ));
