class DayScore {
  final DateTime date;
  final int change;

  DayScore(this.date, this.change);

  DayScore add(int value) {
    return DayScore(date, change + value);
  }
}