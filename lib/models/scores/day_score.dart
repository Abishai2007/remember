import 'package:time_machine/time_machine.dart';

class DayScore {
  final LocalDate date;
  final int change;

  DayScore(this.date, this.change);

  DayScore add(int value) {
    return DayScore(date, change + value);
  }
}