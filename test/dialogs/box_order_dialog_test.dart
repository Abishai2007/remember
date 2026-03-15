import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/dialogs/box_order_dialog.dart';
import 'package:remem_me/models/box.dart';
import 'package:repository/repository.dart';

class MockL10n extends Mock implements L10n {}

class MockSettings extends Mock implements Settings {}

void main() {
  late MockL10n l10n;

  setUp(() {
    l10n = MockL10n();
    when(() => l10n.t8(any())).thenAnswer((inv) {
      return inv.positionalArguments[0] as String;
    });
    I.registerSingleton<L10n>(l10n);
    I.registerSingleton<Settings>(MockSettings());
  });

  tearDown(() => I.reset());

  Future<VerseOrder?> showAndTap(
    WidgetTester tester, {
    required VerseBox tab,
    VerseOrder? prevOrder,
    required String tapLabel,
  }) async {
    VerseOrder? result;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showDialog<VerseOrder>(
                context: context,
                builder: (_) =>
                    BoxOrderDialog(tab: tab, prevOrder: prevOrder),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tapLabel));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('hides LEVEL for NEW box since all levels are -1',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => BoxOrderDialog(
                  tab: VerseBox.NEW, prevOrder: VerseOrder.DATE_DESC),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('VerseOrder.level'), findsNothing);
    expect(find.text('VerseOrder.date'), findsOneWidget);
  });

  testWidgets('first tap on DATE in NEW box returns DATE_DESC',
      (tester) async {
    final result = await showAndTap(tester,
        tab: VerseBox.NEW,
        prevOrder: VerseOrder.CANON_ASC,
        tapLabel: 'VerseOrder.date');
    expect(result, VerseOrder.DATE_DESC);
  });

  testWidgets('first tap on DATE in DUE box returns DATE_ASC',
      (tester) async {
    final result = await showAndTap(tester,
        tab: VerseBox.DUE,
        prevOrder: VerseOrder.LEVEL_ASC,
        tapLabel: 'VerseOrder.date');
    expect(result, VerseOrder.DATE_ASC);
  });

  testWidgets('re-tap on selected option toggles direction',
      (tester) async {
    final result = await showAndTap(tester,
        tab: VerseBox.ALL,
        prevOrder: VerseOrder.CANON_ASC,
        tapLabel: 'VerseOrder.canon');
    expect(result, VerseOrder.CANON_DESC);
  });

  testWidgets('shows direction arrow for selected non-RANDOM option',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => BoxOrderDialog(
                  tab: VerseBox.DUE, prevOrder: VerseOrder.LEVEL_DESC),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
  });

  testWidgets('no direction arrow for RANDOM', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => BoxOrderDialog(
                  tab: VerseBox.ALL, prevOrder: VerseOrder.RANDOM),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);
  });
}
