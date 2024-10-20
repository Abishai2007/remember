import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

class MockL10n extends Mock implements L10n {}

class MockBox extends Mock implements Box<String> {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockStartBloc extends Mock implements StartBloc {}

class MockConnectivityCubit extends Mock implements ConnectivityCubit {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockSettings extends Mock implements Settings {}

class MockReplicationBloc extends Mock implements ReplicationBloc {}

class MockAccountsRepository extends Mock implements AccountsRepository {}

class MockVersesRepository extends Mock implements VersesRepository {}

class MockTagsRepository extends Mock implements TagsRepository {}

class MockTranscriptionCubit extends Mock implements TranscriptionCubit {}

class MockTabBloc extends Mock implements TabBloc {}

class MockSelectionBloc extends Mock implements SelectionBloc {}

class MockAccountsBloc extends Mock implements AccountsBloc {}

class MockUndoBloc extends Mock implements UndoBloc {}

class MockVersesBloc extends Mock implements VersesBloc {}

class MockFilteredVersesBloc extends Mock implements FilteredVersesBloc {}

class MockTaggedVersesBloc extends Mock implements TaggedVersesBloc {}

class MockOrderedVersesNewBloc extends Mock implements OrderedVersesNewBloc {}

class MockOrderedVersesDueBloc extends Mock implements OrderedVersesDueBloc {}

class MockOrderedVersesKnownBloc extends Mock
    implements OrderedVersesKnownBloc {}

class MockOrderedVersesAllBloc extends Mock implements OrderedVersesAllBloc {}

class MockScoresBloc extends Mock implements ScoresBloc {}

class MockTagsBloc extends Mock implements TagsBloc {}

void main() {
  late OuterRouterDelegate routerDelegate;
  late MockNavigationCubit mockNavCubit;
  late MockAuthBloc mockAuthBloc;
  late MockStartBloc mockStartBloc;

  setUpAll(() {
    final l10n = MockL10n();
    I.registerSingleton<L10n>(l10n);
    when(() => l10n.t8(any())).thenReturn('mocked translation');
    when(() => l10n.t8(any(), any())).thenReturn('mocked translation');

    final connectivityCubit = MockConnectivityCubit();
    when(() => connectivityCubit.stream).thenAnswer((_) => NeverStream());
    I.registerSingleton<ConnectivityCubit>(connectivityCubit);

    final box = MockBox();
    final settings = MockSettings();
    I.registerSingleton<Settings>(settings);
    when(() => settings.deviceId).thenReturn(0);
    when(() => settings.listenable(keys: any(named: 'keys'))).thenReturn(ValueNotifier(box));

    final currentAccount = MockCurrentAccount();
    I.registerSingleton<CurrentAccount>(currentAccount);
    when(() => currentAccount.state)
        .thenReturn(Account.fromEntity(AccountEntity('test', id: 1)));
    when(() => currentAccount.stream).thenAnswer((_) => Stream.fromIterable([
          Account.fromEntity(AccountEntity('test', id: 1)),
        ]));
    when(() => currentAccount.selected()).thenAnswer((_) => NeverStream());
    when(() => currentAccount.dailyGoal).thenReturn(0);
    when(() => currentAccount.id).thenReturn(1);
    when(() => currentAccount.langRef).thenReturn(const Locale('en'));
    when(() => currentAccount.language).thenReturn(const Locale('en'));
    when(() => currentAccount.topicPreferred).thenReturn(false);
    when(() => currentAccount.font).thenReturn('serif');

    final replicationBloc = MockReplicationBloc();
    when(() => replicationBloc.stream).thenAnswer((_) => NeverStream());
    when(() => replicationBloc.state).thenReturn(ReplicationInitial());
    I.registerSingleton<ReplicationBloc>(replicationBloc);

    I.registerSingleton<EntitiesRepository<AccountEntity>>(
        MockAccountsRepository());
    I.registerSingleton<EntitiesRepository<VerseEntity>>(
        MockVersesRepository());
    I.registerSingleton<EntitiesRepository<TagEntity>>(
        MockTagsRepository());

    final transcriptionCubit = MockTranscriptionCubit();
    final accountsBloc = MockAccountsBloc();
    final undoBloc = MockUndoBloc();
    final versesBloc = MockVersesBloc();
    final tabBloc = MockTabBloc();
    final selectionBloc = MockSelectionBloc();
    final filteredVersesBloc = MockFilteredVersesBloc();
    final taggedVersesBloc = MockTaggedVersesBloc();
    final versesNewBloc = MockOrderedVersesNewBloc();
    final versesDueBloc = MockOrderedVersesDueBloc();
    final versesKnownBloc = MockOrderedVersesKnownBloc();
    final versesAllBloc = MockOrderedVersesAllBloc();
    final scoresBloc = MockScoresBloc();
    final tagsBloc = MockTagsBloc();

    I.registerSingleton<TranscriptionCubit>(transcriptionCubit);
    I.registerSingleton<AccountsBloc>(accountsBloc);
    I.registerSingleton<TabBloc>(tabBloc);
    I.registerSingleton<SelectionBloc>(selectionBloc);
    I.registerSingleton<FilteredVersesBloc>(filteredVersesBloc);
    I.registerSingleton<TaggedVersesBloc>(taggedVersesBloc);
    I.registerSingleton<OrderedVersesNewBloc>(versesNewBloc);
    I.registerSingleton<OrderedVersesDueBloc>(versesDueBloc);
    I.registerSingleton<OrderedVersesKnownBloc>(versesKnownBloc);
    I.registerSingleton<OrderedVersesAllBloc>(versesAllBloc);
    I.registerSingleton<UndoBloc>(undoBloc);
    I.registerSingleton<VersesBloc>(versesBloc);
    I.registerSingleton<ScoresBloc>(scoresBloc);
    I.registerSingleton<TagsBloc>(tagsBloc);
  });

  setUp(() {
    if (I.isRegistered<NavigationCubit>()) I.unregister<NavigationCubit>();
    if (I.isRegistered<AuthBloc>()) I.unregister<AuthBloc>();
    if (I.isRegistered<StartBloc>()) I.unregister<StartBloc>();

    mockNavCubit = MockNavigationCubit();
    mockAuthBloc = MockAuthBloc();
    mockStartBloc = MockStartBloc();

    I.registerSingleton<NavigationCubit>(mockNavCubit);
    I.registerSingleton<AuthBloc>(mockAuthBloc);
    I.registerSingleton<StartBloc>(mockStartBloc);

    when(() => mockNavCubit.stream).thenAnswer((_) => NeverStream());
    when(() => mockAuthBloc.stream).thenAnswer((_) => NeverStream());
    when(() => mockStartBloc.stream).thenAnswer((_) => NeverStream());
    when(() => mockStartBloc.state).thenReturn(StartInitialState());

    routerDelegate = OuterRouterDelegate();
  });

  group('OuterRouterDelegate', () {
    test('initial state', () {
      when(() => mockNavCubit.state).thenReturn(HomePath());
      expect(routerDelegate.currentConfiguration, isA<AppRoutePath>());
    });

    testWidgets('builds StartScreen for initial state',
        (WidgetTester tester) async {
      when(() => mockNavCubit.state).thenReturn(HomePath());
      when(() => mockAuthBloc.state).thenReturn(NoAuth());

      await tester.pumpWidget(MaterialApp.router(
        routerDelegate: routerDelegate,
        routeInformationParser: AppRouteInformationParser(),
      ));

      expect(find.byType(StartScreen), findsOneWidget);
    });

    /*testWidgets('builds BaseScreen for authenticated user',
        (WidgetTester tester) async {
      when(() => mockNavCubit.state).thenReturn(HomePath());
      when(() => mockAuthBloc.state).thenReturn(
          Access(accessToken: 'accessToken', refreshToken: 'refreshToken'));

      await tester.pumpWidget(MaterialApp.router(
        routerDelegate: routerDelegate,
        routeInformationParser: AppRouteInformationParser(),
      ));

      expect(find.byType(BaseScreen), findsOneWidget);
    });*/

    /*testWidgets('redirects to login for unauthenticated user',
        (WidgetTester tester) async {
      when(() => mockNavCubit.state).thenReturn(HomePath());
      when(() => mockAuthBloc.state).thenReturn(NoAuth());

      await tester.pumpWidget(MaterialApp.router(
        routerDelegate: routerDelegate,
        routeInformationParser: AppRouteInformationParser(),
      ));

      await tester.pumpAndSettle();

      verify(() => mockStartBloc.add(LogInInitiated())).called(1);
      verify(() =>
              mockNavCubit.go(any(that: isA<LoginPath>()), propagates: true))
          .called(1);
    });*/

    test('setNewRoutePath updates navigation state', () async {
      final newPath = LoginPath();
      await routerDelegate.setNewRoutePath(newPath);
      verify(() => mockNavCubit.go(newPath, propagates: true)).called(1);
    });
  });
}
