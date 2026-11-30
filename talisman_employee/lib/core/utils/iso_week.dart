/// ISO-8601 week helpers. `intl` has no week-of-year, and the PHP history page
/// groups by ISO week, so the calculation lives here.
abstract final class IsoWeek {
  static int weeksInYear(int year) {
    final jan1 = DateTime(year, 1, 1).weekday; // Mon=1 … Sun=7
    final isLeap = DateTime(year).isLeapYear;
    if (jan1 == DateTime.thursday) return 53;
    if (isLeap && jan1 == DateTime.wednesday) return 53;
    return 52;
  }

  static int weekOfYear(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays + 1;
    final week = ((dayOfYear - d.weekday + 10) / 7).floor();
    if (week < 1) return weeksInYear(d.year - 1);
    if (week > weeksInYear(d.year)) return 1;
    return week;
  }

  /// Monday 00:00 of the ISO week containing [date].
  static DateTime weekStart(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return d.subtract(Duration(days: d.weekday - 1));
  }
}

extension on DateTime {
  bool get isLeapYear => DateTime(year, 2, 29).month == 2;
}
