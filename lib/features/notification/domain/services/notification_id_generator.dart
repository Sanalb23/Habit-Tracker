/// Generates deterministic 32-bit notification IDs from a habit key and weekday.
class NotificationIdGenerator {
  const NotificationIdGenerator();

  int forHabitWeekday(dynamic habitKey, int weekday) {
    RangeError.checkValueInInterval(
      weekday,
      DateTime.monday,
      DateTime.sunday,
      'weekday',
    );

    var hash = 0;
    for (final code in '$habitKey:$weekday'.codeUnits) {
      hash = (31 * hash + code) & 0x7fffffff;
    }
    return hash;
  }

  List<int> allForHabit(dynamic habitKey) {
    return List<int>.unmodifiable([
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        forHabitWeekday(habitKey, day),
    ]);
  }
}
