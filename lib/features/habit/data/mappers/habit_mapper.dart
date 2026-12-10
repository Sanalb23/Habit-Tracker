import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';

extension HabitHiveModelMapper on HabitHiveModel {
  Habit toDomain() {
    return Habit(
      name: name,
      description: description,
      colorSelected: colorSelected,
      iconSelected: iconSelected,
      goalPerWeek: goalPerWeek,
      completedDates: List<DateTime>.from(completedDates),
      reminder: HabitReminder(
        enabled: reminderEnabled,
        weekdays: List<int>.from(reminderWeekdays),
        hour: reminderHour,
        minute: reminderMinute,
      ),
    );
  }
}

extension HabitDomainMapper on Habit {
  HabitHiveModel toHiveModel() {
    return HabitHiveModel(
      name: name,
      description: description,
      colorSelected: colorSelected,
      iconSelected: iconSelected,
      goalPerWeek: goalPerWeek,
      completedDates: List<DateTime>.from(completedDates),
      reminderEnabled: reminder.enabled,
      reminderWeekdays: List<int>.from(reminder.sortedWeekdays),
      reminderHour: reminder.hour,
      reminderMinute: reminder.minute,
    );
  }
}
