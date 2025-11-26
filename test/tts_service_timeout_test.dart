import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/services/tts_service.dart';

void main() {
  group('TtsService interrupt handler timeout', () {
    test('should timeout after 2 seconds when handler never completes', () async {
      final service = TtsService();
      final neverCompletes = Completer<void>();
      var handlerCalled = false;

      service.registerInterruptHandler('test-key', () {
        handlerCalled = true;
        return neverCompletes.future;
      });

      final stopwatch = Stopwatch()..start();

      await service.notifyInterruptAsync(
        service.interruptHandlers,
        'test-key',
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () => fail('Timeout protection did not work - handler hung for >5s'),
      );

      stopwatch.stop();

      expect(handlerCalled, isTrue, reason: 'Handler should have been called');
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));
    });
  });
}
