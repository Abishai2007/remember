import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/app_core.dart';
import 'package:app_core/src/widgets/form/string_input.dart';
import 'package:app_core/src/widgets/form/text_focus.dart';

// Utility extension for robust widget finding
extension PumpUntilFound on WidgetTester {
  Future<void> pumpUntilFound(Finder finder, {Duration step = const Duration(milliseconds: 10), int maxTries = 100}) async {
    int tries = 0;
    while (tries < maxTries && !any(finder)) {
      await pump(step);
      tries++;
    }
    if (!any(finder)) {
      throw TestFailure('Widget not found: '
          '\u001b[31m$finder\u001b[0m after $maxTries tries');
    }
  }
}

class MockL10n implements L10n {
  @override
  final Locale locale = const Locale('en');
  @override
  Future<void> load() async {}
  @override
  String t8(String key, [List<String>? params]) => key;

  @override
  String joinSentences(String first, String second) => '$first $second';
}

void main() {
  setUpAll(() {
    I.registerSingleton<TextFocus>(TextFocus());
    I.registerSingleton<L10n>(MockL10n());
  });

  testWidgets('StringInput adds and removes focus key', (tester) async {
    final textFocus = I<TextFocus>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StringInput(l10nKey: ''),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.pumpUntilFound(find.byType(TextFormField));
    final field = find.byType(TextFormField);
    await tester.tap(field);
    await tester.pump();
    expect(textFocus.stream, emits(true));
    // Unfocus
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(textFocus.stream, emits(false));
  });

  testWidgets('StringInput accepts text input', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StringInput(l10nKey: ''),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.pumpUntilFound(find.byType(TextFormField));
    final field = find.byType(TextFormField);
    expect(field, findsOneWidget);
    await tester.enterText(field, 'hello');
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
  });
}
