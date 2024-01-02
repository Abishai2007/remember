import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen has a title', (tester) async {
    // Create the widget by telling the tester to build it.
    await tester.pumpWidget(const HomeScreen(false));

    final titleFinder = find.text('Remember Me');
    
    expect(titleFinder, findsOneWidget);
  });
}