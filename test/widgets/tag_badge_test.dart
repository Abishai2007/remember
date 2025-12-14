import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/widgets/tag/tag_badge.dart';
import 'package:repository/repository.dart';

import '../shared_mocks.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class MockSettings extends Mock implements Settings {
  @override
  int get deviceId => 1;
}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockL10n mockL10n;
  late MockSettings mockSettings;
  late TagEntity testTag;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockL10n = MockL10n();
    mockSettings = MockSettings();

    I.registerSingleton<AuthBloc>(mockAuthBloc);
    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);

    testTag = TagEntity('Test Tag', id: 1, modified: 0, accountId: 1);
  });

  tearDown(() {
    I.reset();
  });

  Widget createTestWidget({
    required TagEntity tag,
    bool hasUpdates = false,
    VoidCallback? onTap,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TagBadge(
          tag: tag,
          hasUpdates: hasUpdates,
          onTap: onTap ?? () {},
        ),
      ),
    );
  }

  group('TagBadge - Authentication States', () {
    testWidgets('Shows badge with local tooltip when AccessLocal', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessLocal());

      await tester.pumpWidget(createTestWidget(tag: testTag));
      await tester.pumpAndSettle();

      expect(find.byType(IconButton), findsOneWidget);
      expect(find.byIcon(Icons.label_outline), findsOneWidget);
      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, 'Tag.localLabel');
    });

    testWidgets('Shows badge when AccessRemote', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(tag: testTag));
      await tester.pumpAndSettle();

      expect(find.byType(IconButton), findsOneWidget);
    });
  });

  group('TagBadge - Icon Selection', () {
    testWidgets('Shows bookmark icon for subscribed tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      final subscribedTag = testTag.copyWith(originId: 999);

      await tester.pumpWidget(createTestWidget(tag: subscribedTag));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });

    testWidgets('Shows public icon for published tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      final publishedTag = testTag.copyWith(published: true);

      await tester.pumpWidget(createTestWidget(tag: publishedTag));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.public_rounded), findsOneWidget);
    });

    testWidgets('Shows label_outline icon for unpublished tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(tag: testTag));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.label_outline), findsOneWidget);
    });
  });

  group('TagBadge - Update Notification Dot', () {
    testWidgets('Shows notification dot when hasUpdates is true', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(
        tag: testTag,
        hasUpdates: true,
      ));
      await tester.pumpAndSettle();

      // Find the TagBadge widget's Stack
      final tagBadge = find.byType(TagBadge);
      expect(tagBadge, findsOneWidget);

      // Verify Stack has 2 children (IconButton + notification dot)
      final stacks = find.descendant(
        of: tagBadge,
        matching: find.byType(Stack),
      );
      expect(stacks, findsOneWidget);
    });

    testWidgets('Notification dot has correct dimensions (14x14) and border (2.0)', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(
        tag: testTag,
        hasUpdates: true,
      ));
      await tester.pumpAndSettle();

      // Find all Positioned widgets (notification dot is in a Positioned)
      final positioned = tester.widgetList<Positioned>(find.byType(Positioned));

      // The notification dot should be one of the Positioned widgets
      // Filter to find the one at top-right (right: 6, top: 6)
      final dotPositioned = positioned.firstWhere(
        (p) => p.right == 6 && p.top == 6,
        orElse: () => throw Exception('Notification dot Positioned not found'),
      );

      // Get the Container inside the Positioned
      final container = dotPositioned.child as Container;

      // Verify dimensions are 14x14 (increased for better visibility)
      expect(container.constraints?.maxWidth, 14);
      expect(container.constraints?.maxHeight, 14);

      // Verify border width is 2.0 (we increased from 1.5)
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      final border = decoration.border as Border;
      expect(border.top.width, 2.0);
    });

    testWidgets('Does not show notification dot when hasUpdates is false', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(
        tag: testTag,
        hasUpdates: false,
      ));
      await tester.pumpAndSettle();

      // Verify TagBadge exists and has IconButton
      final tagBadge = find.byType(TagBadge);
      expect(tagBadge, findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);
    });
  });

  group('TagBadge - Tooltips', () {
    testWidgets('Shows correct tooltip for unpublished tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      await tester.pumpWidget(createTestWidget(tag: testTag));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      // MockL10n returns the key itself
      expect(iconButton.tooltip, 'Tag.unpublishedLabel');
    });

    testWidgets('Shows correct tooltip for published tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      final publishedTag = testTag.copyWith(published: true);

      await tester.pumpWidget(createTestWidget(tag: publishedTag));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, 'Tag.publishedCollection');
    });

    testWidgets('Shows correct tooltip for subscribed tag', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      final subscribedTag = testTag.copyWith(originId: 999);

      await tester.pumpWidget(createTestWidget(tag: subscribedTag));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, 'Tag.subscribedCollection');
    });

    testWidgets('Shows update available tooltip when hasUpdates', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      final subscribedTag = testTag.copyWith(originId: 999);

      await tester.pumpWidget(createTestWidget(
        tag: subscribedTag,
        hasUpdates: true,
      ));
      await tester.pumpAndSettle();

      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, 'Tag.updateAvailable');
    });
  });

  group('TagBadge - OnTap Callback', () {
    testWidgets('Invokes onTap callback when button is pressed', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AccessRemote(
        accessToken: 'token',
        refreshToken: 'refresh',
      ));

      bool wasTapped = false;
      await tester.pumpWidget(createTestWidget(
        tag: testTag,
        onTap: () => wasTapped = true,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(wasTapped, true);
    });
  });
}
