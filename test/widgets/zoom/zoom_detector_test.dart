import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/widgets/zoom/zoom_detector.dart';
import 'package:remem_me/widgets/zoom/zoom_cubit.dart';
import 'package:repository/repository.dart';

class MockZoomCubit extends ZoomCubit {
  MockZoomCubit() : super();
  int startCount = 0;
  int updateCount = 0;
  int endCount = 0;
  @override
  void start() => startCount++;
  @override
  Future<void> update(double scale) async {
    updateCount++;
  }

  @override
  void end() => endCount++;
}

class MockSettings extends Fake implements Settings {
  @override
  double? getDouble(String key) => 1.0;
  @override
  Future<void> putDouble(String key, double value) async {}
}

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
          '[31m$finder[0m after $maxTries tries');
    }
  }
}

void main() {
  setUpAll(() {
    I.registerSingleton<Settings>(MockSettings());
    I.registerSingleton<TextFocus>(TextFocus());
    I.registerSingleton<ZoomCubit>(MockZoomCubit());
  });

  testWidgets('ZoomDetector enables/disables gesture callbacks based on TextFocus', (tester) async {
    final textFocus = I<TextFocus>();
    await tester.pumpWidget(MaterialApp(
      home: ZoomDetector(child: Container(key: Key('child'))),
    ));
    await tester.pump(); // Ensure StreamBuilder receives initial value
    // Wait for the GestureDetector to appear
    await tester.pumpUntilFound(find.byType(GestureDetector));
    final gestureFinder = find.byType(GestureDetector);
    expect(gestureFinder, findsOneWidget);
    GestureDetector detector = tester.widget<GestureDetector>(gestureFinder.first);
    // Initially enabled
    expect(detector.onScaleStart, isNotNull);
    // Activate focus (should disable)
    textFocus.addFocusKey('test');
    await tester.pumpAndSettle();
    detector = tester.widget<GestureDetector>(gestureFinder.first);
    expect(detector.onScaleStart, isNull);
    // Deactivate focus (should enable)
    textFocus.removeFocusKey('test');
    await tester.pumpAndSettle();
    detector = tester.widget<GestureDetector>(gestureFinder.first);
    expect(detector.onScaleStart, isNotNull);
  });
}
