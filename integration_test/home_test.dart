import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_core/app_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/main.dart';
import 'package:http/http.dart' as http;
import 'package:repository/repository.dart';

class MockClient extends Mock implements http.Client {}
class MockSettings extends Mock implements Settings {}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
      as IntegrationTestWidgetsFlutterBinding;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final client = MockClient();
  final settings = MockSettings();
  when(() => settings.put(any(), any())).thenAnswer((_) async {});
  injector.registerSingleton<http.Client>(client);

  setUpAll(() {
    registerFallbackValue(Uri());
    registerFallbackValue(Map());
    registerFallbackValue(Object());
  });

  group('Home test', () {
    testWidgets('Logged in user should see boxes with verses',
        (WidgetTester tester) async {

      when(() => client.post(any(),
              body: any(named: 'body'), headers: any(named: 'headers')))
          .thenAnswer((_) async =>
              http.Response('{"detail": "test"}', 401));

      await initApp();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'test@mail.com');
      await tester.enterText(find.byType(TextFormField).last, 'password');
      await tester.tap(find.byKey(ValueKey('submitButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(ValueKey('errorText')), findsOneWidget);
    });

    testWidgets('Successful login should display home screen',
        (WidgetTester tester) async {
      when(() => client.post(any(),
            body: any(named: 'body'), headers: any(named: 'headers')))
            .thenAnswer((_) async =>
            http.Response('{"refresh": "test", "access": "test"}', 200));

      await initApp();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('loginButton')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'test@mail.com');
      await tester.enterText(find.byType(TextFormField).last, 'password');
      await tester.tap(find.byKey(ValueKey('submitButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(ValueKey('homeBar')), findsOneWidget);
    });
  });
}
