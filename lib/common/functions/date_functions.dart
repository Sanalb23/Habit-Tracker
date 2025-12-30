class DateFunctions {
  static bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime startOfWeek(DateTime date) {
    return normalizeDate(date.subtract(Duration(days: date.weekday - 1)));
  }

  static int weeksOfDifference(DateTime date1, DateTime date2) =>
        (date1.difference(date2).inDays / 7).ceil();

        
}
