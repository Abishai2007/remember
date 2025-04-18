import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/app_core.dart';
import 'package:clock/clock.dart';

void main() {
  group('DateService', () {
    late DateService dateService;

    setUp(() {
      dateService = DateService();
    });

    test('today is the same as LocalDate.today', () {
      final today = LocalDate.today();
      expect(dateService.today, today);
    });

    test('now returns the current time in milliseconds', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      expect((dateService.now() - now).abs(), lessThanOrEqualTo(100));
    });

    test('daysFromToday returns the difference in days', () {
      final today = LocalDate.today();
      final tomorrow = today + 1;
      expect(dateService.daysFromToday(tomorrow), 1);
    });

    test('durationUntilDayChanged returns the duration until 02:01h', () {
      withClock(Clock.fixed(DateTime.parse('2024-04-07 18:00:00').toLocal()),
          () {
        final duration = dateService.durationUntilDayChanged();
        var now = clock.now();
        var targetTime = DateTime.parse('2024-04-08 02:01:00').toLocal();
        final expected = targetTime.difference(now);
        expect(duration.inSeconds, expected.inSeconds);
      });
    });

    test('updateToday updates the todayStream', () {
      final today = LocalDate.today();
      final tomorrow = today + 1;
      withClock(Clock.fixed(tomorrow.toDateTimeLocal().add(Duration(hours: 3))),
          () async {
        final future = dateService.todayStream.skip(1).first;
        dateService.updateToday();
        final emittedValue = await future;
        expect(emittedValue, tomorrow);
      });
    });
  });
}
