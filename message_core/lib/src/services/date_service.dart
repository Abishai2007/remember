import 'package:intl/intl.dart';

class DateService {
  static final _instance = DateService._internal();
  static final _iso = DateFormat("yyyy-MM-dd");

  factory DateService() {
    return _instance;
  }

  DateService._internal();

  static DateTime _todayWithOffset() => offset2h(DateTime.now());

  static DateTime offset2h(DateTime date) {
    return atStartOfDay(date.subtract(Duration(hours: 2)));
  }

  static DateTime atStartOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Today's date with an offset of 2h
  DateTime get today => _todayWithOffset();

  int now() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  DateTime parse(String dateString) {
    return DateTime.parse(dateString);
  }

  int daysFromToday(DateTime date) {
    return date.difference(today).inDays;
  }

  String formatIso(DateTime date) {
    return _iso.format(date);
  }
}
