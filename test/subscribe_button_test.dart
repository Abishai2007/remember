import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/widgets/button/subscribe_button.dart';
import 'package:repository/repository.dart';

class MockL10n extends Mock implements L10n {}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockCurrentAccount extends Mock implements CurrentAccount {}

class MockSubscriptionService extends Mock implements SubscriptionService {}

class MockNavigationCubit extends Mock implements NavigationCubit {}

class MockTabBloc extends Mock implements TabBloc {}

class AppRoutePathFake extends Fake implements AppRoutePath {}

void main() {
  late MockL10n l10n;
  late MockAuthBloc authBloc;
  late MockCurrentAccount currentAccount;
  late MockSubscriptionService subscriptionService;
  late MockNavigationCubit navigationCubit;
  late MockTabBloc tabBloc;

  setUpAll(() {
    registerFallbackValue(AppRoutePathFake());
    registerFallbackValue(const TabUpdated(VerseBox.NEW));
  });

  Widget createTestWidget({int deckId = 1, int publisherId = 2}) {
    return MaterialApp(
      home: Scaffold(
        body: SubscribeButton(
          deckId: deckId,
          publisherId: publisherId,
        ),
      ),
    );
  }

  setUp(() {
    l10n = MockL10n();
    when(() => l10n.t8(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return key;
    });
    when(() => l10n.t8(any(), any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return key;
    });
    I.registerSingleton<L10n>(l10n);

    authBloc = MockAuthBloc();
    I.registerSingleton<AuthBloc>(authBloc);

    currentAccount = MockCurrentAccount();
    I.registerSingleton<CurrentAccount>(currentAccount);

    subscriptionService = MockSubscriptionService();
    I.registerSingleton<SubscriptionService>(subscriptionService);

    navigationCubit = MockNavigationCubit();
    when(() => navigationCubit.go(any())).thenReturn(null);
    I.registerSingleton<NavigationCubit>(navigationCubit);

    tabBloc = MockTabBloc();
    when(() => tabBloc.add(any())).thenReturn(null);
    I.registerSingleton<TabBloc>(tabBloc);
  });

  tearDown(() {
    I.reset();
  });

  group('SubscribeButton - Authentication States', () {
    testWidgets('Shows disabled button when not authenticated', (tester) async {
      when(() => authBloc.state).thenReturn(const NoAuth());
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.onPressed, isNull);
      expect(find.byIcon(Icons.bookmark_add_rounded), findsOneWidget);
    });

    testWidgets('Shows disabled button when no current account',
        (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      when(() => currentAccount.state).thenReturn(null);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.onPressed, isNull);
    });

    testWidgets('Shows disabled button for own collection', (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget(publisherId: 1));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.onPressed, isNull);
    });

    testWidgets('Shows enabled button when authenticated and not own collection',
        (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget(publisherId: 2));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.onPressed, isNotNull);
    });
  });

  group('SubscribeButton - Subscription States', () {
    testWidgets('Shows subscribed icon when already subscribed',
        (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(1)).thenReturn(true);

      await tester.pumpWidget(createTestWidget(deckId: 1));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark_added_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_add_rounded), findsNothing);
    });

    testWidgets('Shows subscribe icon when not subscribed', (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(1)).thenReturn(false);

      await tester.pumpWidget(createTestWidget(deckId: 1));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark_add_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_added_rounded), findsNothing);
    });
  });

  group('SubscribeButton - Subscribe Action', () {
    testWidgets('Button is enabled when can subscribe', (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(1)).thenReturn(false);

      await tester.pumpWidget(createTestWidget(deckId: 1, publisherId: 2));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.onPressed, isNotNull);
    });
  });

  group('SubscribeButton - Tooltips', () {
    testWidgets('Shows login required tooltip when not authenticated',
        (tester) async {
      when(() => authBloc.state).thenReturn(const NoAuth());
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, contains('User.login.required'));
    });

    testWidgets('Shows account missing tooltip when no current account',
        (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      when(() => currentAccount.state).thenReturn(null);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, contains('Account.missing'));
    });

    testWidgets('Shows own collection tooltip for own collection',
        (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget(publisherId: 1));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, equals('Subscription.ownCollection'));
    });

    testWidgets('Shows subscribe tooltip when can subscribe', (tester) async {
      when(() => authBloc.state).thenReturn(const AccessLocal());
      final account = Account.fromEntity(
        AccountEntity('test', id: 1, modified: 1000, modifiedBy: 123),
      );
      when(() => currentAccount.state).thenReturn(account);
      when(() => currentAccount.id).thenReturn(1);
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget(publisherId: 2));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, equals('Subscription.subscribe'));
    });
  });

  group('SubscribeButton - Styling', () {
    testWidgets('Has disabledColor from AppTheme', (tester) async {
      when(() => authBloc.state).thenReturn(const NoAuth());
      when(() => subscriptionService.isSubscribed(any())).thenReturn(false);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.disabledColor, isNotNull);
    });
  });
}
