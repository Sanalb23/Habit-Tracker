import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

abstract interface class NotificationRepository {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> openNotificationSettings();

  Future<void> syncHabitReminders(
    dynamic habitKey,
    Habit habit, {
    DateTime? now,
  });

  Future<void> cancelHabitReminders(dynamic habitKey);

  Future<void> syncAllHabitReminders(
    Map<dynamic, Habit> habits, {
    DateTime? now,
  });
}
