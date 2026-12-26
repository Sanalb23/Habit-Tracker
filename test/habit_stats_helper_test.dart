import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/common/functions/habit_stats_helper.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

void main() {
  group('Habit.getBestStreak', () {
    test('returns 0 when habit has no completed dates or never met goal', () {
      final reference = DateTime(2026, 12, 26);
      const emptyHabit = Habit(name: 'Empty', goalPerWeek: 2);
      final unmetHabit = Habit(
        name: 'Unmet',
        goalPerWeek: 3,
        completedDates: [DateTime(2026, 12, 21), DateTime(2026, 12, 22)],
      );

      expect(emptyHabit.getBestStreak(reference), 0);
      expect(unmetHabit.getBestStreak(reference), 0);
    });

    test('preserves historical record even after streak is broken', () {
      // Reference week: Monday 2026-12-21 .. Sunday 2026-12-27
      final reference = DateTime(2026, 12, 26);
      final habit = Habit(
        name: 'Workout',
        goalPerWeek: 2,
        completedDates: [
          // 3 consecutive weeks meeting goal (Nov 23, Nov 30, Dec 7)
          DateTime(2026, 11, 23),
          DateTime(2026, 11, 25),
          DateTime(2026, 11, 30),
          DateTime(2026, 12, 2),
          DateTime(2026, 12, 7),
          DateTime(2026, 12, 9),
          // Week of Dec 14 missed (0 completions -> breaks current streak)
          // Current week Dec 21 meets goal (1 week current streak)
          DateTime(2026, 12, 21),
          DateTime(2026, 12, 23),
        ],
      );

      expect(habit.getCurrentStreak(reference), 1);
      expect(habit.getBestStreak(reference), 3);
    });
  });

  group('HabitStatsHelper.calculate', () {
    test('returns zeroed summary when there are no habits', () {
      final summary = HabitStatsHelper.calculate(
        const {},
        referenceDate: DateTime(2026, 12, 26),
      );

      expect(summary.completedToday, 0);
      expect(summary.totalHabits, 0);
      expect(summary.weeklyCompliancePercent, 0);
      expect(summary.bestStreakWeeks, 0);
      expect(summary.habitPerformances, isEmpty);
    });

    test(
      'computes completedToday, capped average weekly compliance (85%), and historical best streak',
      () {
        // Saturday 2026-12-26 (Week starts Monday 2026-12-21)
        final today = DateTime(2026, 12, 26);

        // Habit 1: 5/7 this week, completed today
        final h1 = Habit(
          name: 'Drink water',
          goalPerWeek: 7,
          completedDates: [
            DateTime(2026, 12, 21),
            DateTime(2026, 12, 22),
            DateTime(2026, 12, 23),
            DateTime(2026, 12, 24),
            DateTime(2026, 12, 26), // today
          ],
        );

        // Habit 2: 7/5 this week (over-completed -> capped at 100%), not completed today ( wait: 7 days Mon..Sun includes Sat, let's test 6/5 Mon..Fri+Sun or test completedToday = 2 )
        // Let's make Habit 2 have 6/5 without Saturday (Mon, Tue, Wed, Thu, Fri, Sun) OR Habit 2 completed today and Habit 3 & 4 not completed today!
        final h2Dates = <DateTime>[
          // 4 historical consecutive weeks meeting goal of 5 before a break:
          for (int w = 5; w >= 2; w--)
            for (int d = 0; d < 5; d++) DateTime(2026, 12, 21 - w * 7 + d),
          // Week w=1 missed -> current streak will just be 1, historical best = 4!
          // Current week: 6 completions (exceeds goal of 5), including today (Dec 26)
          DateTime(2026, 12, 21),
          DateTime(2026, 12, 22),
          DateTime(2026, 12, 23),
          DateTime(2026, 12, 24),
          DateTime(2026, 12, 25),
          DateTime(2026, 12, 26), // today
        ];
        final h2 = Habit(name: 'Read', goalPerWeek: 5, completedDates: h2Dates);

        // Habit 3: 2/3 this week, not completed today
        final h3 = Habit(
          name: 'Gym',
          goalPerWeek: 3,
          completedDates: [DateTime(2026, 12, 21), DateTime(2026, 12, 23)],
        );

        // Habit 4: 4/4 this week, not completed today
        final h4 = Habit(
          name: 'Music',
          goalPerWeek: 4,
          completedDates: [
            DateTime(2026, 12, 21),
            DateTime(2026, 12, 22),
            DateTime(2026, 12, 23),
            DateTime(2026, 12, 24),
          ],
        );

        final summary = HabitStatsHelper.calculate({
          0: h1,
          1: h2,
          2: h3,
          3: h4,
        }, referenceDate: today);

        expect(summary.completedToday, 2);
        expect(summary.totalHabits, 4);
        // (5/7 + 1.0 + 2/3 + 1.0) / 4 = 84.52% -> 85%
        expect(summary.weeklyCompliancePercent, 85);
        // Historical best streak from h2 is 4 (even though h2 current streak is 1)
        expect(h2.getCurrentStreak(today), 1);
        expect(summary.bestStreakWeeks, 4);
        expect(summary.habitPerformances.length, 4);
        expect(summary.habitPerformances[1].progressFraction, 1.0);
        expect(summary.habitPerformances[1].thisWeekProgress, 6);
      },
    );
  });
}
