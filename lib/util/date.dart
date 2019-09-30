import '../l10n.dart';

/// Compares a DateTime to today in days
class FromToday {
  FromToday(this.l10ns);

  final L10ns l10ns;

  String format(DateTime dt) {
    if(dt == null) {
      return '';
    }
    var days = _toDate(dt).difference(_today()).inDays;
    if(days > 1) {
      return l10ns.translate('inDays', [days.toString()]);
    } else if(days == 1) {
      return l10ns.translate('tomorrow');
    } else if (days == 0) {
      return l10ns.translate('today');
    } else if (days == -1) {
      return l10ns.translate('yesterday');
    } else {
      return l10ns.translate('forDays', [(-days).toString()]);
    }
  }

  static bool isFuture(DateTime dt) {
    return _toDate(dt).difference(_today()).inDays > 0;
  }

  static DateTime _today() {
    return _toDate(DateTime.now());
  }

  static DateTime _toDate(DateTime dt) {
    dt = dt.subtract(Duration(hours: 2));
    return DateTime(dt.year, dt.month, dt.day);
  }

}