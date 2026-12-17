import 'package:habit_tracker/common/functions/date_functions.dart';

enum DayCompletionStatus { empty, completed, today }

enum ProgressPeriod { week, month, year, allTime }

class HabitProgressHelper {
  static Set<DateTime> normalizeDates(Iterable<DateTime> dates) {
    return dates.map(DateFunctions.normalizeDate).toSet();
  }

  static DayCompletionStatus dayStatus(
    DateTime day, {
    required Set<DateTime> completedDays,
    required DateTime today,
  }) {
    final normalizedDay = DateFunctions.normalizeDate(day);
    if (completedDays.contains(normalizedDay)) {
      return DayCompletionStatus.completed;
    }
    if (DateFunctions.sameDay(normalizedDay, today)) {
      return DayCompletionStatus.today;
    }
    return DayCompletionStatus.empty;
  }

  static List<DateTime> weekDays(DateTime referenceDate, {int weekOffset = 0}) {
    final currentMonday = DateFunctions.startOfWeek(referenceDate);
    final targetMonday = DateTime(
      currentMonday.year,
      currentMonday.month,
      currentMonday.day + weekOffset * 7,
    );

    return List.generate(
      7,
      (i) =>
          DateTime(targetMonday.year, targetMonday.month, targetMonday.day + i),
    );
  }

  static DateTime shiftMonth(DateTime referenceDate, int monthOffset) {
    return DateTime(referenceDate.year, referenceDate.month + monthOffset, 1);
  }

  static List<DateTime?> monthGridDays(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1;
    final totalCells = leadingEmpty + daysInMonth;
    final trailingEmpty = (7 - (totalCells % 7)) % 7;

    return [
      ...List<DateTime?>.filled(leadingEmpty, null),
      ...List<DateTime?>.generate(
        daysInMonth,
        (i) => DateTime(year, month, i + 1),
      ),
      ...List<DateTime?>.filled(trailingEmpty, null),
    ];
  }

  static List<List<DateTime?>> yearWeeks(int year) {
    final firstDay = DateTime(year, 1, 1);
    final lastDay = DateTime(year, 12, 31);
    final startMonday = DateFunctions.startOfWeek(firstDay);
    final endMonday = DateFunctions.startOfWeek(lastDay);

    final weeks = <List<DateTime?>>[];
    var cursor = startMonday;
    while (!cursor.isAfter(endMonday)) {
      weeks.add(
        List<DateTime?>.generate(7, (i) {
          final day = DateTime(cursor.year, cursor.month, cursor.day + i);
          return day.year == year ? day : null;
        }),
      );
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 7);
    }

    return weeks;
  }

  static List<List<DateTime?>> allTimeWeeks(
    Set<DateTime> completedDays,
    DateTime today, {
    int minWeeks = 16,
  }) {
    final currentMonday = DateFunctions.startOfWeek(today);
    final minStartMonday = DateTime(
      currentMonday.year,
      currentMonday.month,
      currentMonday.day - (minWeeks - 1) * 7,
    );

    var startMonday = minStartMonday;
    if (completedDays.isNotEmpty) {
      final earliest = completedDays.reduce((a, b) => a.isBefore(b) ? a : b);
      final earliestMonday = DateFunctions.startOfWeek(earliest);
      if (earliestMonday.isBefore(startMonday)) {
        startMonday = earliestMonday;
      }
    }

    final weeks = <List<DateTime?>>[];
    var cursor = startMonday;
    while (!cursor.isAfter(currentMonday)) {
      weeks.add(
        List<DateTime?>.generate(
          7,
          (i) => DateTime(cursor.year, cursor.month, cursor.day + i),
        ),
      );
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 7);
    }

    return weeks;
  }

  static int countCompletedInRange(
    Set<DateTime> completedDays,
    DateTime start,
    DateTime end,
  ) {
    final normalizedStart = DateFunctions.normalizeDate(start);
    final normalizedEnd = DateFunctions.normalizeDate(end);

    return completedDays.where((day) {
      return !day.isBefore(normalizedStart) && !day.isAfter(normalizedEnd);
    }).length;
  }
}
