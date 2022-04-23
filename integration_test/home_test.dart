import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/main.dart';
import 'package:remem_me/widgets/box/box.dart';
import 'package:repository/repository.dart';

class MockClient extends Mock implements http.Client {}
class MockSettings extends Mock implements Settings {}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
      as IntegrationTestWidgetsFlutterBinding;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final client = MockClient();
  final settings = MockSettings();
  inject.registerSingleton<http.Client>(client);
  inject.registerSingleton<Settings>(settings);

  setUpAll(() {
    registerFallbackValue(Uri());
    registerFallbackValue(Map());
    registerFallbackValue(Object());
    when(() => client.get(any(), headers: any(named: 'headers')))
        .thenThrow(SocketException('No connection'));
    when(() => settings.put(any(), any())).thenAnswer((_) async {});
    when(() => settings.get(Settings.ACCESS_TOKEN)).thenReturn('access');
    when(() => settings.get(Settings.REFRESH_TOKEN)).thenReturn('refresh');
  });

  group('Home test', () {
    testWidgets('Logged in user should see boxes with verses',
        (WidgetTester tester) async {

      await initApp();
      final versesBloc = inject.get<VersesBloc>();
      await tester.pumpAndSettle();

      expectLater(
          versesBloc.stream,
          emitsInOrder([
            isA<EntitiesLoadInProgress<VerseEntity>>(),
            isA<EntitiesLoadSuccess<VerseEntity>>(),
          ])).then((_) {
        verify(() => client.get(any(), headers: any(named: 'headers')))
            .called(4);
      });
      expect(find.byKey(ValueKey('homeBar')), findsOneWidget);
      expect(find.byElementType(SelectableVerseTile), findsOneWidget);
    });

  });
}
