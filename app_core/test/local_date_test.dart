import 'package:app_core/app_core.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('LocalDate', () {

    test(
        'should represent the same date regardless of the system timezone', () {
      // Create a LocalDate for a specific date (e.g., July 17, 2023)
      final year = 2023;
      final month = 7;
      final day = 17;
      final date = LocalDate(year, month, day);

      // Create a DateTime in UTC for the same date
      final utcDateTime = DateTime.utc(year, month, day);

      // Get the epochDay from the LocalDate
      final localDateEpochDay = date.epochDay;

      // Calculate the epochDay from the UTC DateTime
      final utcEpochDay = utcDateTime
          .difference(DateTime.utc(1970, 1, 1))
          .inDays;

      // The test will fail if LocalDate uses the local timezone, as the epochDay
      // will be different from the UTC epochDay in most timezones.
      expect(localDateEpochDay, utcEpochDay,
          reason: 'LocalDate should use UTC internally');
    });

    test('should convert to DateTime at midnight UTC', () {
      final year = 2024;
      final month = 3;
      final day = 1;
      final date = LocalDate(year, month, day);

      final dateTime = date.toDateTime();

      // Check if the DateTime is at midnight UTC
      expect(dateTime.hour, 0);
      expect(dateTime.minute, 0);
      expect(dateTime.second, 0);
      expect(dateTime.millisecond, 0);
      expect(dateTime.microsecond, 0);
      expect(dateTime.isUtc, true);
    });

  });

  group('DST Edge Cases', () {
    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('America/Los_Angeles'));
    });

    test('Adding day across spring DST transition', () async {
      // US DST starts March 10, 2024 (2 AM -> 3 AM)
      final preDst = DateTime(2024, 3, 10); // Local time (EST)
      final localDate = LocalDate(preDst.year, preDst.month, preDst.day);

      expect((localDate + 1).formatIso(), '2024-03-11'); // Should pass?
      // Actual result depends on machine timezone - could fail with DST-aware arithmetic
    });

    test('Today() calculation during DST transition', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-03-11 03:00:00-04:00')), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-03-11'); // Might fail due to UTC/local mismatch
      });
    });

    test('Evening should be current local date', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-04-07 18:00:00').toLocal()), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-04-07'); // Might fail due to UTC/local mismatch
      });
    });

    test('Late night should be current local date', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-04-07 23:00:00').toLocal()), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-04-07'); // Might fail due to UTC/local mismatch
      });
    });

    test('Night should be current local date', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-04-07 23:00:00').toLocal()), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-04-07'); // Might fail due to UTC/local mismatch
      });
    });

    test('Late night should be yesterday', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-04-08 01:00:00').toLocal()), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-04-07'); // Might fail due to UTC/local mismatch
      });
    });

    test('Early morning should be today', () async {
      await withClock(Clock.fixed(DateTime.parse('2024-04-08 03:00:00').toLocal()), () {
        final today = LocalDate.today();
        expect(today.formatIso(), '2024-04-08'); // Might fail due to UTC/local mismatch
      });
    });

    test('Date subtraction across DST boundary', () {
      final date1 = LocalDate.parse('2024-03-11');
      final date2 = LocalDate.parse('2024-03-10');
      expect(date1.diff(date2), 1); // Could fail due to DST-affected day calculation
    });
  });

  group('Parsing & Formatting', () {
    test('Round-trip parsing during DST', () {
      const isoDate = '2024-03-10';
      expect(LocalDate.parse(isoDate).formatIso(), isoDate); // Depends on local TZ parsing
    });
  });
}