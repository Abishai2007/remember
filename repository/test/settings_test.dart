import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {}

void main() {
  group('Settings appVersion', () {
    late MockSettings mockSettings;

    setUp(() {
      mockSettings = MockSettings();

      // Reset GetIt
      I.reset();
      I.registerSingleton<Settings>(mockSettings);
    });

    tearDown(() {
      I.reset();
    });

    test('appVersion returns null when not set', () {
      when(() => mockSettings.appVersion).thenReturn(null);

      expect(I<Settings>().appVersion, isNull);
    });

    test('appVersion returns stored value when set', () {
      when(() => mockSettings.appVersion).thenReturn('2.5.0+123');

      expect(I<Settings>().appVersion, '2.5.0+123');
    });

    test('setAppVersion is called with version string', () async {
      when(() => mockSettings.setAppVersion(any())).thenAnswer((_) async {});

      await I<Settings>().setAppVersion('3.0.0+456');

      verify(() => mockSettings.setAppVersion('3.0.0+456')).called(1);
    });

    test('APP_VERSION constant is correctly defined', () {
      // Verify the constant exists and has the expected value
      expect(Settings.APP_VERSION, 'app_version');
    });
  });
}
