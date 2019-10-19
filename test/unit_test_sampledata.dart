import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/ui/overview_page.dart';

void main() {
  // Define a test. The TestWidgets function also provides a WidgetTester
  // to work with. The WidgetTester allows building and interacting
  // with widgets in the test environment.
  testWidgets('OverviewPage has default title MyVerses', (WidgetTester tester) async {
    // Create the widget by telling the tester to build it.
    await tester.pumpWidget(OverviewPage());

    // Create the Finders.
    final sampleCollectionName = find.text('MyVerses');
    final firstVerseReference = find.text('Genesis 39:20-21');
    final firstVerseSource = find.text('ESV');
    final firstVerseTopic = find.text('The Lord Being with You');

    // Use the `findsOneWidget` matcher provided by flutter_test to
    // verify that the Text widgets appear exactly once in the widget tree.
    expect(sampleCollectionName, findsOneWidget);
    expect(firstVerseReference, findsOneWidget);
    expect(firstVerseSource, findsOneWidget);
    expect(firstVerseTopic, findsOneWidget);
  });
}
