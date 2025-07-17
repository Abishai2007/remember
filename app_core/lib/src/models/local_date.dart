import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:clock/clock.dart';

/// Represents a date without a time zone.
class LocalDate implements Comparable<LocalDate> {
  final int epochDay;

  LocalDate(int year, int month, int day)
      : epochDay = DateTime.utc(year, month, day)
            .difference(DateTime.utc(1970, 1, 1))
            .inDays;

  const LocalDate.epoch(this.epochDay);

  // parses a string in the format 'yyyy-MM-dd' to a LocalDate
  LocalDate.parse(String isoString)
      : epochDay = DateTime.utc(
          int.parse(isoString.substring(0, 4)),
          int.parse(isoString.substring(5, 7)),
          int.parse(isoString.substring(8, 10)),
        ).difference(DateTime.utc(1970, 1, 1)).inDays;

  LocalDate operator +(int days) => LocalDate.epoch(epochDay + days);

  LocalDate operator -(int days) => LocalDate.epoch(epochDay - days);

  int diff(LocalDate other) => epochDay - other.epochDay;

  bool operator <(LocalDate other) => epochDay < other.epochDay;

  bool operator >(LocalDate other) => epochDay > other.epochDay;

  bool operator <=(LocalDate other) => epochDay <= other.epochDay;

  bool operator >=(LocalDate other) => epochDay >= other.epochDay;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalDate &&
          runtimeType == other.runtimeType &&
          epochDay == other.epochDay;

  /// the date of the local time zone with a 2h delay
  static LocalDate today() {
    final now = clock.now().subtract(Duration(hours: 2));
    return LocalDate(now.year, now.month, now.day);
  }

  int get year => toDateTimeUtc().year;
  int get month => toDateTimeUtc().month;
  int get day => toDateTimeUtc().day;

  @override
  int get hashCode => epochDay.hashCode;

  // converts the LocalDate to a DateTime in UTC
  DateTime toDateTimeUtc() {
    return DateTime.utc(1970, 1, 1).add(Duration(days: epochDay));
  }

  // converts the LocalDate to a DateTime of the current timezone
  DateTime toDateTimeLocal() {
    return DateTime(1970, 1, 1).add(Duration(days: epochDay));
  }

  @override
  String toString() {
    return 'LocalDate { epochDay: $epochDay, iso: ${formatIso()} }';
  }

  // converts the LocalDate to a string in the format 'yyyy-MM-dd'
  String formatIso() {
    return toDateTimeUtc().toIso8601String().substring(0, 10);
  }

  String formatVerbose(LocalDate date, Locale locale) {
    // Format the date using DateFormat.yMMMMd (e.g., "17 de julio de 2015")
    return DateFormat.yMMMMd(locale.toLanguageTag()).format(date.toDateTimeUtc());
  }

  String formatDayOfWeek(Locale locale) {
    // Format the day of the week using DateFormat.EEEE (e.g., "viernes")
    return DateFormat.E(locale.toLanguageTag()).format(toDateTimeUtc());
  }

  String yMMMd(Locale locale) {
    return DateFormat.yMMMd(locale.toLanguageTag())
        .format(toDateTimeUtc());
  }

  /// Returns the month and year in the user's locale (e.g., "June 2025" in English or "Juni 2025" in German)
  String yMMMM(Locale locale) {
    return DateFormat.yMMMM(locale.toLanguageTag())
        .format(toDateTimeUtc());
  }

  String Md() {
    return DateFormat.Md().format(toDateTimeUtc());
  }

  /// Returns the first day of the week (Sunday) that contains this date
  LocalDate startOfWeek() {
    final dateTime = toDateTimeUtc();
    // Calculate how many days to subtract to get to Sunday (first day of week)
    // Sunday is 7 in DateTime's weekday (DateTime uses 1 for Monday, 7 for Sunday)
    // But we want Sunday as day 0, so we use modulo 7
    final daysToSubtract = dateTime.weekday % 7;
    final startOfWeekDate = dateTime.subtract(Duration(days: daysToSubtract));
    return LocalDate(startOfWeekDate.year, startOfWeekDate.month, startOfWeekDate.day);
  }

  /// Format the date in a standard format suitable for display
  String formatDate(Locale locale) {
    return DateFormat.yMMMd(locale.toLanguageTag()).format(toDateTimeUtc());
  }

  String formatShortDate(Locale locale) {
    return DateFormat.MMMd(locale.toLanguageTag()).format(toDateTimeUtc());
  }

  /// Subtracts the specified number of days from this date.
  /// Returns a new LocalDate representing the result.
  LocalDate minusDays(int days) {
    return LocalDate.epoch(epochDay - days);
  }

  /// Returns the number of days between this date and the specified date.
  /// If the specified date is after this date, the result is positive.
  /// If the specified date is before this date, the result is negative.
  /// If the dates are the same, the result is zero.
  int daysSince(LocalDate other) {
    return other.epochDay - epochDay;
  }

  @override
  int compareTo(LocalDate other) => epochDay.compareTo(other.epochDay);
}
