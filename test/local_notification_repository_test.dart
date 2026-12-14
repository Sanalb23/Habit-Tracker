import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';
import 'package:habit_tracker/features/notification/data/datasources/local_notification_data_source.dart';
import 'package:habit_tracker/features/notification/data/repositories/local_notification_repository.dart';
import 'package:habit_tracker/features/notification/domain/services/notification_id_generator.dart';
import 'package:mocktail/mocktail.dart';

class MockLocalNotificationDataSource extends Mock
    implements LocalNotificationDataSource {}

void main() {
  group('LocalNotificationRepository', () {
    late MockLocalNotificationDataSource dataSource;
    late NotificationIdGenerator idGenerator;
    late LocalNotificationRepository repository;

    setUp(() {
      dataSource = MockLocalNotificationDataSource();
      idGenerator = const NotificationIdGenerator();

      when(() => dataSource.initialize()).thenAnswer((_) async {});
      when(() => dataSource.requestPermissions()).thenAnswer((_) async => true);
      when(
        () => dataSource.openNotificationSettings(),
      ).thenAnswer((_) async {});
      when(() => dataSource.cancel(any())).thenAnswer((_) async {});
      when(() => dataSource.cancelAll()).thenAnswer((_) async {});
      when(
        () => dataSource.scheduleNotification(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledDate: any(named: 'scheduledDate'),
          repeatWeekly: any(named: 'repeatWeekly'),
          channelId: any(named: 'channelId'),
          channelName: any(named: 'channelName'),
          channelDescription: any(named: 'channelDescription'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async {});

      repository = LocalNotificationRepository(
        dataSource: dataSource,
        idGenerator: idGenerator,
      );
    });

    test(
      'does NOT send a notification today when habit is completed before the reminder time',
      () async {
        // Wednesday 2026-12-09 at 08:30 AM (before 20:00 reminder)
        final now = DateTime(2026, 12, 9, 8, 30);
        const habitKey = 'habit-read';
        final completedTodayHabit = Habit(
          name: 'Read',
          description: 'Read 20 pages',
          completedDates: [DateTime(2026, 12, 9)],
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 20,
            minute: 0,
          ),
        );

        await repository.syncHabitReminders(
          habitKey,
          completedTodayHabit,
          now: now,
        );

        final wednesdayId = idGenerator.forHabitWeekday(
          habitKey,
          DateTime.wednesday,
        );

        // Today's reminder must be cancelled explicitly.
        verify(() => dataSource.cancel(wednesdayId)).called(1);

        // No notification may be scheduled for today (2026-12-09), and the
        // rescheduled next-week reminder must NOT use repeatWeekly=true (which
        // would cause the OS to still fire later today).
        verifyNever(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 9, 20, 0),
            repeatWeekly: any(named: 'repeatWeekly'),
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: any(named: 'payload'),
          ),
        );

        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: 'Time for Read',
            body: 'Read 20 pages',
            scheduledDate: DateTime(2026, 12, 16, 20, 0),
            repeatWeekly: false,
            channelId: LocalNotificationRepository.reminderChannelId,
            channelName: 'Habit Reminders',
            channelDescription:
                'Scheduled reminders to help you stay consistent with your habits.',
            payload: habitKey,
          ),
        ).called(1);
      },
    );

    test(
      'schedules today notification when habit is NOT completed before the reminder time',
      () async {
        // Wednesday 2026-12-09 at 08:30 AM (before 20:00 reminder)
        final now = DateTime(2026, 12, 9, 8, 30);
        const habitKey = 7;
        const habit = Habit(
          name: 'Meditate',
          reminder: HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 20,
            minute: 0,
          ),
        );

        await repository.syncHabitReminders(habitKey, habit, now: now);

        final wednesdayId = idGenerator.forHabitWeekday(
          habitKey,
          DateTime.wednesday,
        );

        verifyNever(() => dataSource.cancel(wednesdayId));
        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: 'Time for Meditate',
            body: "Don't forget to complete Meditate today!",
            scheduledDate: DateTime(2026, 12, 9, 20, 0),
            repeatWeekly: true,
            channelId: LocalNotificationRepository.reminderChannelId,
            channelName: 'Habit Reminders',
            channelDescription:
                'Scheduled reminders to help you stay consistent with your habits.',
            payload: '7',
          ),
        ).called(1);
      },
    );

    test(
      'restores today notification if user uncompletes the habit before the reminder time',
      () async {
        final now = DateTime(2026, 12, 9, 10, 0); // Wednesday 10:00 AM
        const habitKey = 12;
        const baseHabit = Habit(
          name: 'Stretch',
          reminder: HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 18,
            minute: 30,
          ),
        );

        final completed = baseHabit.toggleCompleted(now);
        await repository.syncHabitReminders(habitKey, completed, now: now);

        final wednesdayId = idGenerator.forHabitWeekday(
          habitKey,
          DateTime.wednesday,
        );

        // After completing: skipped today, scheduled one-shot next week.
        verify(() => dataSource.cancel(wednesdayId)).called(1);
        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 16, 18, 30),
            repeatWeekly: false,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: any(named: 'payload'),
          ),
        ).called(1);

        // User uncompletes before 18:30 -> today's reminder is restored.
        final uncompleted = completed.toggleCompleted(now);
        await repository.syncHabitReminders(habitKey, uncompleted, now: now);

        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 9, 18, 30),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: any(named: 'payload'),
          ),
        ).called(1);
      },
    );

    test(
      'schedules next week as recurring when completed AFTER the reminder time has passed',
      () async {
        // Wednesday 2026-12-09 at 21:15 (after 20:00 reminder)
        final now = DateTime(2026, 12, 9, 21, 15);
        const habitKey = 3;
        final habit = Habit(
          name: 'Journal',
          completedDates: [DateTime(2026, 12, 9)],
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 20,
            minute: 0,
          ),
        );

        await repository.syncHabitReminders(habitKey, habit, now: now);

        final wednesdayId = idGenerator.forHabitWeekday(
          habitKey,
          DateTime.wednesday,
        );

        verifyNever(() => dataSource.cancel(wednesdayId));
        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 16, 20, 0),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: any(named: 'payload'),
          ),
        ).called(1);
      },
    );

    test(
      'schedules configured weekdays and cancels unselected weekdays',
      () async {
        // Tuesday 2026-12-08 at 09:00
        final now = DateTime(2026, 12, 8, 9, 0);
        const habitKey = 5;
        final habit = Habit(
          name: 'Gym',
          completedDates: [DateTime(2026, 12, 8)],
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
            hour: 19,
            minute: 45,
          ),
        );

        await repository.syncHabitReminders(habitKey, habit, now: now);

        // Selected weekdays scheduled with exact upcoming dates
        verify(
          () => dataSource.scheduleNotification(
            id: idGenerator.forHabitWeekday(habitKey, DateTime.wednesday),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 9, 19, 45),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '5',
          ),
        ).called(1);
        verify(
          () => dataSource.scheduleNotification(
            id: idGenerator.forHabitWeekday(habitKey, DateTime.friday),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 11, 19, 45),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '5',
          ),
        ).called(1);
        verify(
          () => dataSource.scheduleNotification(
            id: idGenerator.forHabitWeekday(habitKey, DateTime.monday),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 14, 19, 45),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '5',
          ),
        ).called(1);

        // Unselected weekdays cancelled
        for (final day in [
          DateTime.tuesday,
          DateTime.thursday,
          DateTime.saturday,
          DateTime.sunday,
        ]) {
          verify(
            () => dataSource.cancel(idGenerator.forHabitWeekday(habitKey, day)),
          ).called(1);
        }
      },
    );

    test(
      'cancels all 7 weekday IDs and schedules nothing when reminder is disabled',
      () async {
        const habitKey = 99;
        const habit = Habit(
          name: 'Drink water',
          reminder: HabitReminder(
            enabled: false,
            weekdays: [DateTime.monday, DateTime.tuesday],
            hour: 10,
            minute: 0,
          ),
        );

        await repository.syncHabitReminders(
          habitKey,
          habit,
          now: DateTime(2026, 12, 9, 8, 0),
        );

        for (final id in idGenerator.allForHabit(habitKey)) {
          verify(() => dataSource.cancel(id)).called(1);
        }
        verifyNever(
          () => dataSource.scheduleNotification(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: any(named: 'scheduledDate'),
            repeatWeekly: any(named: 'repeatWeekly'),
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: any(named: 'payload'),
          ),
        );
      },
    );

    test(
      'cancelHabitReminders cancels every deterministic ID for the habit key',
      () async {
        const habitKey = 'custom-key';

        await repository.cancelHabitReminders(habitKey);

        for (final id in idGenerator.allForHabit(habitKey)) {
          verify(() => dataSource.cancel(id)).called(1);
        }
      },
    );

    test(
      'syncAllHabitReminders restores weekly recurrence on a subsequent day',
      () async {
        // Thursday 2026-12-10: habit was completed yesterday (Wednesday)
        final thursday = DateTime(2026, 12, 10, 9, 0);
        final habit = Habit(
          name: 'Run',
          completedDates: [DateTime(2026, 12, 9)],
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 18,
            minute: 0,
          ),
        );

        await repository.syncAllHabitReminders({0: habit}, now: thursday);

        verify(
          () => dataSource.scheduleNotification(
            id: idGenerator.forHabitWeekday(0, DateTime.wednesday),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 16, 18, 0),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '0',
          ),
        ).called(1);
      },
    );

    test(
      'delegates initialize, requestPermissions, and openNotificationSettings to LocalNotificationDataSource',
      () async {
        when(
          () => dataSource.requestPermissions(),
        ).thenAnswer((_) async => false);

        await repository.initialize();
        final granted = await repository.requestPermissions();
        await repository.openNotificationSettings();

        expect(granted, isFalse);
        verify(() => dataSource.initialize()).called(1);
        verify(() => dataSource.requestPermissions()).called(1);
        verify(() => dataSource.openNotificationSettings()).called(1);
      },
    );

    test(
      'uses updated NotificationStrings from stringsProvider when resyncing reminders',
      () async {
        var useSpanish = false;
        final localizedRepo = LocalNotificationRepository(
          dataSource: dataSource,
          idGenerator: idGenerator,
          stringsProvider: () => useSpanish
              ? NotificationStrings(
                  channelName: 'Recordatorios de hábitos',
                  channelDescription: 'Descripción en español',
                  titleBuilder: (name) => 'Hora de $name',
                  defaultBodyBuilder: (name) =>
                      '¡No olvides completar $name hoy!',
                )
              : const NotificationStrings(),
        );

        final now = DateTime(2026, 12, 9, 8, 30);
        final habit = Habit(
          name: 'Meditar',
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.wednesday],
            hour: 20,
            minute: 0,
          ),
        );

        await localizedRepo.syncAllHabitReminders({'h1': habit}, now: now);
        useSpanish = true;
        await localizedRepo.syncAllHabitReminders({'h1': habit}, now: now);

        final wednesdayId = idGenerator.forHabitWeekday(
          'h1',
          DateTime.wednesday,
        );
        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: 'Hora de Meditar',
            body: '¡No olvides completar Meditar hoy!',
            scheduledDate: DateTime(2026, 12, 9, 20, 0),
            repeatWeekly: true,
            channelId: LocalNotificationRepository.reminderChannelId,
            channelName: 'Recordatorios de hábitos',
            channelDescription: 'Descripción en español',
            payload: 'h1',
          ),
        ).called(1);
      },
    );
  });
}
