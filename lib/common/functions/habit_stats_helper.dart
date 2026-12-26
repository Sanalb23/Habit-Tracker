import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

class HabitPerformanceItem {
  final dynamic key;
  final Habit habit;
  final int thisWeekProgress;
  final int goalPerWeek;
  final double progressFraction;
  final int currentStreak;

  const HabitPerformanceItem({
    required this.key,
    required this.habit,
    required this.thisWeekProgress,
    required this.goalPerWeek,
    required this.progressFraction,
    required this.currentStreak,
  });
}

class HabitStatsSummary {
  final int completedToday;
  final int totalHabits;
  final int weeklyCompliancePercent;
  final int bestStreakWeeks;
  final List<HabitPerformanceItem> habitPerformances;

  const HabitStatsSummary({
    required this.completedToday,
    required this.totalHabits,
    required this.weeklyCompliancePercent,
    required this.bestStreakWeeks,
    required this.habitPerformances,
  });
}

class HabitStatsHelper {
  static HabitStatsSummary calculate(
    Map<dynamic, Habit> habits, {
    DateTime? referenceDate,
  }) {
    final today = referenceDate ?? DateTime.now();
    if (habits.isEmpty) {
      return const HabitStatsSummary(
        completedToday: 0,
        totalHabits: 0,
        weeklyCompliancePercent: 0,
        bestStreakWeeks: 0,
        habitPerformances: [],
      );
    }

    int completedToday = 0;
    double complianceSum = 0;
    int bestStreak = 0;
    final performances = <HabitPerformanceItem>[];

    for (final entry in habits.entries) {
      final habit = entry.value;
      if (habit.isCompletedToday(today)) {
        completedToday++;
      }

      final thisWeek = habit.getThisWeekProgress(today);
      final safeGoal = habit.goalPerWeek <= 0 ? 1 : habit.goalPerWeek;
      final fraction = (thisWeek / safeGoal).clamp(0.0, 1.0);
      complianceSum += fraction;

      final habitBestStreak = habit.getBestStreak(today);
      if (habitBestStreak > bestStreak) {
        bestStreak = habitBestStreak;
      }

      performances.add(
        HabitPerformanceItem(
          key: entry.key,
          habit: habit,
          thisWeekProgress: thisWeek,
          goalPerWeek: habit.goalPerWeek,
          progressFraction: fraction,
          currentStreak: habit.getCurrentStreak(today),
        ),
      );
    }

    final weeklyCompliancePercent = ((complianceSum / habits.length) * 100)
        .round();

    return HabitStatsSummary(
      completedToday: completedToday,
      totalHabits: habits.length,
      weeklyCompliancePercent: weeklyCompliancePercent,
      bestStreakWeeks: bestStreak,
      habitPerformances: performances,
    );
  }
}
