import '../l10n.dart';

/// Compares a DateTime to today in days
class FromToday {
  FromToday(this.l10ns);

  final L10ns l10ns;

  String format(DateTime dt) {
    if(dt == null) {
      return '';
    }
    var days = DateUtil.toDate(dt).difference(DateUtil.today()).inDays;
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
    return DateUtil.toDate(dt).difference(DateUtil.today()).inDays > 0;
  }

}


class DateUtil {

  static DateTime today() {
    return toDate(DateTime.now());
  }

  static DateTime toDate(DateTime dt) {
    dt = dt.subtract(Duration(hours: 2));
    return DateTime(dt.year, dt.month, dt.day);
  }

  static int toDays(DateTime dt) {
    return toDate(dt).difference(DateTime.fromMillisecondsSinceEpoch(0)).inDays;
  }

}