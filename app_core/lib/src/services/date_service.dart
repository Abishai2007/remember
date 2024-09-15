import 'package:rxdart/rxdart.dart';
import 'package:time_machine/time_machine.dart';

class DateService {
  static final _instance = DateService._internal();

  late BehaviorSubject<LocalDate> _todaySubject;

  factory DateService() {
    return _instance;
  }

  DateService._internal() {
    _todaySubject = BehaviorSubject.seeded(today);
  }

  static LocalDate _todayWithOffset() => offset2h(LocalDateTime.now());

  static LocalDate offset2h(LocalDateTime dateTime) {
    return dateTime.subtractHours(2).calendarDate;
  }

  static LocalDate atStartOfDay(LocalDateTime dateTime) {
    return dateTime.calendarDate;
  }

  /// Today's date with an offset of 2h
  LocalDate get today => _todayWithOffset();

  Stream<LocalDate> get todayStream {
    return _todaySubject.stream;
  }

  int now() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  int daysFromToday(LocalDate date) {
    return date.epochDay - today.epochDay;
  }

  /// Duration until 02:01h
  Duration durationUntilDayChanged() {
    return LocalTime.maxValue
        .periodSince(LocalDateTime.now().subtractMinutes(121).clockTime)
        .toTime()
        .toDuration;
  }

  void updateToday() {
    if (_todaySubject.value != today) {
      _todaySubject.add(today);
    }
  }
}
