import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/notification/data/datasources/local_notification_data_source.dart';
import 'package:habit_tracker/features/notification/domain/repositories/notification_repository.dart';
import 'package:habit_tracker/features/notification/domain/services/notification_id_generator.dart';

class NotificationStrings {
  final String channelName;
  final String channelDescription;
  final String Function(String habitName) titleBuilder;
  final String Function(String habitName) defaultBodyBuilder;

  const NotificationStrings({
    this.channelName = 'Habit Reminders',
    this.channelDescription =
        'Scheduled reminders to help you stay consistent with your habits.',
    this.titleBuilder = _defaultTitle,
    this.defaultBodyBuilder = _defaultBody,
  });

  static String _defaultTitle(String habitName) => 'Time for $habitName';
  static String _defaultBody(String habitName) =>
      "Don't forget to complete $habitName today!";
}

class LocalNotificationRepository implements NotificationRepository {
  static const String reminderChannelId = 'habit_reminders_channel';

  final LocalNotificationDataSource _dataSource;
  final NotificationIdGenerator _idGenerator;
  final DateTime Function() _clock;
  final NotificationStrings Function() _stringsProvider;

  LocalNotificationRepository({
    required LocalNotificationDataSource dataSource,
    NotificationIdGenerator idGenerator = const NotificationIdGenerator(),
    DateTime Function()? clock,
    NotificationStrings Function()? stringsProvider,
  }) : _dataSource = dataSource,
       _idGenerator = idGenerator,
       _clock = clock ?? DateTime.now,
       _stringsProvider = stringsProvider ?? _defaultStrings;

  static NotificationStrings _defaultStrings() => const NotificationStrings();

  @override
  Future<void> initialize() => _dataSource.initialize();

  @override
  Future<bool> requestPermissions() => _dataSource.requestPermissions();

  @override
  Future<void> openNotificationSettings() =>
      _dataSource.openNotificationSettings();

  @override
  Future<void> syncHabitReminders(
    dynamic habitKey,
    Habit habit, {
    DateTime? now,
  }) async {
    final reminder = habit.reminder;
    if (!reminder.isActive) {
      await cancelHabitReminders(habitKey);
      return;
    }

    final referenceNow = now ?? _clock();
    final strings = _stringsProvider();
    final activeWeekdays = reminder.sortedWeekdays.toSet();
    final title = strings.titleBuilder(habit.name);
    final trimmedDescription = habit.description.trim();
    final body = trimmedDescription.isNotEmpty
        ? trimmedDescription
        : strings.defaultBodyBuilder(habit.name);

    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      final notificationId = _idGenerator.forHabitWeekday(habitKey, weekday);

      if (!activeWeekdays.contains(weekday)) {
        await _dataSource.cancel(notificationId);
        continue;
      }

      final schedule = _computeScheduleForWeekday(
        habit: habit,
        weekday: weekday,
        now: referenceNow,
      );

      if (schedule.skipToday) {
        await _dataSource.cancel(notificationId);
      }

      await _dataSource.scheduleNotification(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: schedule.scheduledDate,
        repeatWeekly: schedule.repeatWeekly,
        channelId: reminderChannelId,
        channelName: strings.channelName,
        channelDescription: strings.channelDescription,
        payload: habitKey.toString(),
      );
    }
  }

  @override
  Future<void> cancelHabitReminders(dynamic habitKey) async {
    for (final id in _idGenerator.allForHabit(habitKey)) {
      await _dataSource.cancel(id);
    }
  }

  @override
  Future<void> syncAllHabitReminders(
    Map<dynamic, Habit> habits, {
    DateTime? now,
  }) async {
    final referenceNow = now ?? _clock();
    for (final entry in habits.entries) {
      await syncHabitReminders(entry.key, entry.value, now: referenceNow);
    }
  }

  _WeekdaySchedule _computeScheduleForWeekday({
    required Habit habit,
    required int weekday,
    required DateTime now,
  }) {
    final reminder = habit.reminder;

    if (weekday == now.weekday) {
      final todayAtReminderTime = DateTime(
        now.year,
        now.month,
        now.day,
        reminder.hour,
        reminder.minute,
      );

      if (todayAtReminderTime.isAfter(now)) {
        if (habit.isCompletedOn(now)) {
          // Completed today before the reminder time: cancel today's reminder
          // and schedule a non-recurring notification for next week so the OS
          // does not fire a recurring day-of-week trigger later today.
          return _WeekdaySchedule(
            scheduledDate: todayAtReminderTime.add(const Duration(days: 7)),
            repeatWeekly: false,
            skipToday: true,
          );
        }

        return _WeekdaySchedule(
          scheduledDate: todayAtReminderTime,
          repeatWeekly: true,
          skipToday: false,
        );
      }

      return _WeekdaySchedule(
        scheduledDate: todayAtReminderTime.add(const Duration(days: 7)),
        repeatWeekly: true,
        skipToday: false,
      );
    }

    final daysUntil = (weekday - now.weekday + 7) % 7;
    final targetDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: daysUntil));

    return _WeekdaySchedule(
      scheduledDate: DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        reminder.hour,
        reminder.minute,
      ),
      repeatWeekly: true,
      skipToday: false,
    );
  }
}

class _WeekdaySchedule {
  final DateTime scheduledDate;
  final bool repeatWeekly;
  final bool skipToday;

  const _WeekdaySchedule({
    required this.scheduledDate,
    required this.repeatWeekly,
    required this.skipToday,
  });
}
