import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/notification/data/datasources/local_notification_data_source.dart';
import 'package:habit_tracker/features/notification/data/repositories/local_notification_repository.dart';
import 'package:habit_tracker/features/notification/domain/repositories/notification_repository.dart';
import 'package:habit_tracker/features/notification/domain/services/notification_id_generator.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/providers/notification_provider.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

class MockLocalNotificationDataSource extends Mock
    implements LocalNotificationDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Habit());
  });

  group('habitsListProvider', () {
    late MockHabitRepository habitRepository;
    late MockNotificationRepository notificationRepository;
    late DateTime fixedNow;
    late ProviderContainer container;

    setUp(() {
      habitRepository = MockHabitRepository();
      notificationRepository = MockNotificationRepository();
      fixedNow = DateTime(2026, 12, 9, 10, 0); // Wednesday 10:00 AM

      when(() => habitRepository.getHabitKeys()).thenReturn([]);
      when(
        () => notificationRepository.syncHabitReminders(
          any(),
          any(),
          now: any(named: 'now'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => notificationRepository.cancelHabitReminders(any()),
      ).thenAnswer((_) async {});

      container = ProviderContainer(
        overrides: [
          habitRepositoryProvider.overrideWithValue(habitRepository),
          notificationRepositoryProvider.overrideWithValue(
            notificationRepository,
          ),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
      );
      addTearDown(container.dispose);
    });

    test('loads initial habits from HabitRepository on build', () {
      const readHabit = Habit(name: 'Read', goalPerWeek: 3);
      const runHabit = Habit(name: 'Run', goalPerWeek: 5);

      when(() => habitRepository.getHabitKeys()).thenReturn([0, 1]);
      when(() => habitRepository.getHabit(0)).thenReturn(readHabit);
      when(() => habitRepository.getHabit(1)).thenReturn(runHabit);

      final habits = container.read(habitsListProvider);

      expect(habits, {0: readHabit, 1: runHabit});
      verify(() => habitRepository.getHabitKeys()).called(1);
      verify(() => habitRepository.getHabit(0)).called(1);
      verify(() => habitRepository.getHabit(1)).called(1);
      verifyNoMoreInteractions(habitRepository);
    });

    test(
      'addHabit delegates to repository, reloads state, and skips sync when reminder is inactive',
      () async {
        const habit = Habit(name: 'Read', goalPerWeek: 3);
        var notificationCount = 0;

        container.listen(habitsListProvider, (_, _) {
          notificationCount++;
        });

        when(() => habitRepository.addHabit(habit)).thenAnswer((_) async {
          when(() => habitRepository.getHabitKeys()).thenReturn([0]);
          when(() => habitRepository.getHabit(0)).thenReturn(habit);
          return 0;
        });

        await container.read(habitsListProvider.notifier).addHabit(habit);

        expect(container.read(habitsListProvider), {0: habit});
        expect(notificationCount, 1);
        verify(() => habitRepository.addHabit(habit)).called(1);
        verifyNever(
          () => notificationRepository.syncHabitReminders(
            any(),
            any(),
            now: any(named: 'now'),
          ),
        );
      },
    );

    test(
      'addHabit syncs reminders using the generated key when reminder is active',
      () async {
        const habit = Habit(
          name: 'Read',
          goalPerWeek: 3,
          reminder: HabitReminder(
            enabled: true,
            weekdays: [DateTime.monday, DateTime.wednesday],
            hour: 20,
            minute: 0,
          ),
        );

        when(() => habitRepository.addHabit(habit)).thenAnswer((_) async {
          when(() => habitRepository.getHabitKeys()).thenReturn([42]);
          when(() => habitRepository.getHabit(42)).thenReturn(habit);
          return 42;
        });

        await container.read(habitsListProvider.notifier).addHabit(habit);

        verify(() => habitRepository.addHabit(habit)).called(1);
        verify(
          () => notificationRepository.syncHabitReminders(
            42,
            habit,
            now: fixedNow,
          ),
        ).called(1);
      },
    );

    test(
      'editHabit delegates to repository, syncs reminders, and reloads state',
      () async {
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
        final editedHabit = initialHabit.copyWith(
          name: 'Read 30 min',
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.friday],
            hour: 19,
            minute: 0,
          ),
        );
        var notificationCount = 0;

        when(() => habitRepository.getHabitKeys()).thenReturn([0]);
        when(() => habitRepository.getHabit(0)).thenReturn(initialHabit);

        container.listen(habitsListProvider, (_, _) {
          notificationCount++;
        });

        when(() => habitRepository.updateHabit(0, editedHabit)).thenAnswer((
          _,
        ) async {
          when(() => habitRepository.getHabit(0)).thenReturn(editedHabit);
        });

        await container
            .read(habitsListProvider.notifier)
            .editHabit(0, editedHabit);

        expect(container.read(habitsListProvider), {0: editedHabit});
        expect(notificationCount, 1);
        verify(() => habitRepository.updateHabit(0, editedHabit)).called(1);
        verify(
          () => notificationRepository.syncHabitReminders(
            0,
            editedHabit,
            now: fixedNow,
          ),
        ).called(1);
      },
    );

    test(
      'toggleHabitCompleted updates habit via repository, syncs reminders, and reloads state',
      () async {
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
        var notificationCount = 0;

        when(() => habitRepository.getHabitKeys()).thenReturn([0]);
        when(() => habitRepository.getHabit(0)).thenReturn(initialHabit);

        container.listen(habitsListProvider, (_, _) {
          notificationCount++;
        });

        when(() => habitRepository.updateHabit(0, any())).thenAnswer((
          invocation,
        ) async {
          final updated = invocation.positionalArguments[1] as Habit;
          when(() => habitRepository.getHabit(0)).thenReturn(updated);
        });

        await container
            .read(habitsListProvider.notifier)
            .toggleHabitCompleted(0);

        final updatedState = container.read(habitsListProvider);
        expect(updatedState[0]!.isCompletedToday(fixedNow), isTrue);
        expect(notificationCount, 1);

        final captured =
            verify(
                  () => habitRepository.updateHabit(0, captureAny()),
                ).captured.single
                as Habit;
        expect(captured.name, initialHabit.name);
        expect(captured.isCompletedToday(fixedNow), isTrue);
        verify(
          () => notificationRepository.syncHabitReminders(
            0,
            captured,
            now: fixedNow,
          ),
        ).called(1);
      },
    );

    test(
      'toggleHabitCompleted with past date toggles that date while syncing reminders with now',
      () async {
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
        final pastDate = DateTime(2026, 12, 10);

        when(() => habitRepository.getHabitKeys()).thenReturn([0]);
        when(() => habitRepository.getHabit(0)).thenReturn(initialHabit);
        when(() => habitRepository.updateHabit(0, any())).thenAnswer((
          invocation,
        ) async {
          final updated = invocation.positionalArguments[1] as Habit;
          when(() => habitRepository.getHabit(0)).thenReturn(updated);
        });

        await container
            .read(habitsListProvider.notifier)
            .toggleHabitCompleted(0, date: pastDate);

        final updatedHabit = container.read(habitsListProvider)[0]!;
        expect(updatedHabit.isCompletedOn(pastDate), isTrue);
        expect(updatedHabit.isCompletedToday(fixedNow), isFalse);
        verify(
          () => notificationRepository.syncHabitReminders(
            0,
            updatedHabit,
            now: fixedNow,
          ),
        ).called(1);
      },
    );

    test(
      'removeHabit delegates to repository, cancels reminders, and reloads state',
      () async {
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
        var notificationCount = 0;

        when(() => habitRepository.getHabitKeys()).thenReturn([0]);
        when(() => habitRepository.getHabit(0)).thenReturn(initialHabit);

        container.listen(habitsListProvider, (_, _) {
          notificationCount++;
        });

        when(() => habitRepository.deleteHabit(0)).thenAnswer((_) async {
          when(() => habitRepository.getHabitKeys()).thenReturn([]);
        });

        await container.read(habitsListProvider.notifier).removeHabit(0);

        expect(container.read(habitsListProvider), isEmpty);
        expect(notificationCount, 1);
        verify(() => habitRepository.deleteHabit(0)).called(1);
        verify(() => notificationRepository.cancelHabitReminders(0)).called(1);
      },
    );
  });

  group('habitsListProvider + LocalNotificationRepository integration', () {
    test(
      'completing a habit before reminder time cancels today notification and skips sending today',
      () async {
        final habitRepository = MockHabitRepository();
        final dataSource = MockLocalNotificationDataSource();
        const idGenerator = NotificationIdGenerator();

        // Wednesday 2026-12-09 at 10:00 AM, reminder configured for 20:00
        final beforeReminderTime = DateTime(2026, 12, 9, 10, 0);
        const habitKey = 7;
        var storedHabit = const Habit(
          name: 'Exercise',
          reminder: HabitReminder(
            enabled: true,
            weekdays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
            hour: 20,
            minute: 0,
          ),
        );

        when(() => habitRepository.getHabitKeys()).thenReturn([habitKey]);
        when(
          () => habitRepository.getHabit(habitKey),
        ).thenAnswer((_) => storedHabit);
        when(() => habitRepository.updateHabit(habitKey, any())).thenAnswer((
          invocation,
        ) async {
          storedHabit = invocation.positionalArguments[1] as Habit;
        });

        when(() => dataSource.cancel(any())).thenAnswer((_) async {});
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

        final notificationRepository = LocalNotificationRepository(
          dataSource: dataSource,
          idGenerator: idGenerator,
          clock: () => beforeReminderTime,
        );

        final container = ProviderContainer(
          overrides: [
            habitRepositoryProvider.overrideWithValue(habitRepository),
            notificationRepositoryProvider.overrideWithValue(
              notificationRepository,
            ),
            clockProvider.overrideWithValue(() => beforeReminderTime),
          ],
        );
        addTearDown(container.dispose);

        // User completes the habit at 10:00 AM (10 hours before 20:00 reminder).
        await container
            .read(habitsListProvider.notifier)
            .toggleHabitCompleted(habitKey);

        final wednesdayId = idGenerator.forHabitWeekday(
          habitKey,
          DateTime.wednesday,
        );

        // Today's Wednesday reminder is cancelled and postponed to next week
        // without weekly component matching so it will not fire today.
        verify(() => dataSource.cancel(wednesdayId)).called(1);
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
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 16, 20, 0),
            repeatWeekly: false,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '7',
          ),
        ).called(1);

        // Friday and Monday reminders remain recurring as expected.
        verify(
          () => dataSource.scheduleNotification(
            id: idGenerator.forHabitWeekday(habitKey, DateTime.friday),
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 11, 20, 0),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '7',
          ),
        ).called(1);

        // User uncompletes before 20:00 -> today's reminder is scheduled again.
        await container
            .read(habitsListProvider.notifier)
            .toggleHabitCompleted(habitKey);

        verify(
          () => dataSource.scheduleNotification(
            id: wednesdayId,
            title: any(named: 'title'),
            body: any(named: 'body'),
            scheduledDate: DateTime(2026, 12, 9, 20, 0),
            repeatWeekly: true,
            channelId: any(named: 'channelId'),
            channelName: any(named: 'channelName'),
            channelDescription: any(named: 'channelDescription'),
            payload: '7',
          ),
        ).called(1);
      },
    );
  });
}
