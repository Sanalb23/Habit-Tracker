import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit_reminder.freezed.dart';

@freezed
class HabitReminder with _$HabitReminder {
  const HabitReminder._();

  const factory HabitReminder({
    @Default(false) bool enabled,
    @Default(<int>[]) List<int> weekdays,
    @Default(9) int hour,
    @Default(0) int minute,
  }) = _HabitReminder;

  bool get isActive => enabled && sortedWeekdays.isNotEmpty;

  bool hasWeekday(int weekday) => weekdays.contains(weekday);

  List<int> get sortedWeekdays {
    final normalized =
        weekdays
            .where((day) => day >= DateTime.monday && day <= DateTime.sunday)
            .toSet()
            .toList()
          ..sort();
    return List<int>.unmodifiable(normalized);
  }
}
