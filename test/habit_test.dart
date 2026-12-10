import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/data/mappers/habit_mapper.dart';
import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';

void main() {
  group('Habit domain entity', () {
    test(
      'is immutable and copyWith returns a new instance without mutating original',
      () {
        final habit = Habit(
          name: 'Read',
          description: 'Read 20 pages',
          colorSelected: 1,
          iconSelected: 2,
          goalPerWeek: 3,
          completedDates: [DateTime(2026, 12, 1)],
        );

        // Entity list itself is unmodifiable (EqualUnmodifiableListView via freezed).
        expect(
          () => habit.completedDates.add(DateTime(2026, 12, 3)),
          throwsUnsupportedError,
        );

        final updated = habit.copyWith(name: 'Exercise', goalPerWeek: 5);
        expect(updated.name, 'Exercise');
        expect(updated.goalPerWeek, 5);
        expect(updated.description, 'Read 20 pages');
        expect(updated.colorSelected, 1);
        expect(updated.iconSelected, 2);
        expect(updated.completedDates, habit.completedDates);

        // Original remains unchanged.
        expect(habit.name, 'Read');
        expect(habit.goalPerWeek, 3);
      },
    );

    test('toggleCompleted adds and removes a completion date immutably', () {
      final day = DateTime(2026, 12, 5, 14, 30);
      final habit = Habit(name: 'Meditate');

      final completed = habit.toggleCompleted(day);
      expect(habit.completedDates, isEmpty);
      expect(completed.isCompletedToday(day), isTrue);
      expect(completed.completedDates, [DateTime(2026, 12, 5)]);

      final uncompleted = completed.toggleCompleted(day);
      expect(completed.isCompletedToday(day), isTrue);
      expect(uncompleted.isCompletedToday(day), isFalse);
      expect(uncompleted.completedDates, isEmpty);
    });

    test('calculates weekly progress and current streak accurately', () {
      // Reference week: Monday 2026-11-30 .. Sunday 2026-12-06
      final reference = DateTime(2026, 12, 5);
      final habit = Habit(
        name: 'Run',
        goalPerWeek: 2,
        completedDates: [
          // Two weeks ago (2026-11-16 week): 2 completions (goal met)
          DateTime(2026, 11, 17),
          DateTime(2026, 11, 19),
          // Last week (2026-11-23 week): 2 completions (goal met)
          DateTime(2026, 11, 24),
          DateTime(2026, 11, 26),
          // This week (2026-11-30 week): 1 completion (not yet met)
          DateTime(2026, 12, 2),
        ],
      );

      expect(habit.getAllWeeksProgress(reference), [2, 2, 1]);
      expect(habit.getThisWeekProgress(reference), 1);
      expect(habit.getCurrentStreak(reference), 2);

      final afterMeetingGoal = habit.toggleCompleted(reference);
      expect(afterMeetingGoal.getThisWeekProgress(reference), 2);
      expect(afterMeetingGoal.getCurrentStreak(reference), 3);
    });
  });

  group('HabitReminder entity', () {
    test('normalizes weekdays and computes isActive accurately', () {
      const disabled = HabitReminder(
        enabled: false,
        weekdays: [DateTime.monday],
      );
      const emptyDays = HabitReminder(enabled: true, weekdays: []);
      const unsortedWithDuplicates = HabitReminder(
        enabled: true,
        weekdays: [DateTime.friday, DateTime.monday, DateTime.friday, 0, 9],
        hour: 21,
        minute: 15,
      );

      expect(disabled.isActive, isFalse);
      expect(emptyDays.isActive, isFalse);
      expect(unsortedWithDuplicates.isActive, isTrue);
      expect(unsortedWithDuplicates.sortedWeekdays, [
        DateTime.monday,
        DateTime.friday,
      ]);
      expect(unsortedWithDuplicates.hasWeekday(DateTime.monday), isTrue);
      expect(unsortedWithDuplicates.hasWeekday(DateTime.tuesday), isFalse);
    });
  });

  group('HabitHiveModel mapper', () {
    test(
      'round-trips between Habit and HabitHiveModel preserving all fields including reminders',
      () {
        final habit = Habit(
          name: 'Drink water',
          description: '2L daily',
          colorSelected: 3,
          iconSelected: 4,
          goalPerWeek: 7,
          completedDates: [DateTime(2026, 12, 4), DateTime(2026, 12, 5)],
          reminder: const HabitReminder(
            enabled: true,
            weekdays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
            hour: 8,
            minute: 30,
          ),
        );

        final HabitHiveModel hiveModel = habit.toHiveModel();
        expect(hiveModel.name, habit.name);
        expect(hiveModel.description, habit.description);
        expect(hiveModel.colorSelected, habit.colorSelected);
        expect(hiveModel.iconSelected, habit.iconSelected);
        expect(hiveModel.goalPerWeek, habit.goalPerWeek);
        expect(hiveModel.completedDates, habit.completedDates);
        expect(hiveModel.reminderEnabled, isTrue);
        expect(hiveModel.reminderWeekdays, [
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        expect(hiveModel.reminderHour, 8);
        expect(hiveModel.reminderMinute, 30);

        final restored = hiveModel.toDomain();
        expect(restored, habit);
      },
    );
  });
}
