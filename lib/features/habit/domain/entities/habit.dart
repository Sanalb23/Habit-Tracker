import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habit_tracker/common/functions/date_functions.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';

part 'habit.freezed.dart';

@freezed
class Habit with _$Habit {
  const Habit._();

  const factory Habit({
    @Default('') String name,
    @Default('') String description,
    @Default(0) int colorSelected,
    @Default(0) int iconSelected,
    @Default(1) int goalPerWeek,
    @Default(<DateTime>[]) List<DateTime> completedDates,
    @Default(HabitReminder()) HabitReminder reminder,
  }) = _Habit;

  Habit toggleCompleted([DateTime? referenceDate]) {
    final targetDate = referenceDate ?? DateTime.now();

    if (!isCompletedOn(targetDate)) {
      return addCompletedDate(targetDate);
    }

    final updatedDates = completedDates
        .where((date) => !DateFunctions.sameDay(date, targetDate))
        .toList();

    return copyWith(completedDates: updatedDates);
  }

  Habit addCompletedDate([DateTime? date]) {
    final normalized = DateFunctions.normalizeDate(date ?? DateTime.now());

    final exists = completedDates.any(
      (existing) => DateFunctions.sameDay(normalized, existing),
    );

    if (exists) return this;

    return copyWith(completedDates: [...completedDates, normalized]);
  }

  List<int> getAllWeeksProgress([DateTime? referenceDate]) {
    if (completedDates.isEmpty) return [];

    final List<DateTime> completedWeeksStartOfWeeks =
        completedDates.map(DateFunctions.startOfWeek).toList()..sort();

    final Set<DateTime> weeksSet = completedWeeksStartOfWeeks.toSet();
    final List<int> weeksProgress = [];

    DateTime? last;
    for (final curr in weeksSet) {
      if (last != null) {
        final int weeksDifference = DateFunctions.weeksOfDifference(curr, last);

        if (weeksDifference > 1) {
          weeksProgress.addAll(List.filled(weeksDifference - 1, 0));
        }
      }
      weeksProgress.add(
        completedWeeksStartOfWeeks.where((x) => x == curr).length,
      );

      last = curr;
    }

    final DateTime todayStartOfWeek = DateFunctions.startOfWeek(
      referenceDate ?? DateTime.now(),
    );

    if (weeksSet.last.isBefore(todayStartOfWeek)) {
      final int weeksDifference = DateFunctions.weeksOfDifference(
        todayStartOfWeek,
        weeksSet.last,
      );

      if (weeksDifference > 0) {
        weeksProgress.addAll(List.filled(weeksDifference, 0));
      }
    }

    return weeksProgress;
  }

  int getCurrentStreak([DateTime? referenceDate]) {
    final weeksProgress = getAllWeeksProgress(referenceDate);
    if (weeksProgress.isEmpty) return 0;

    int streakCounter = getThisWeekProgress(referenceDate) >= goalPerWeek
        ? 1
        : 0;

    for (var i = weeksProgress.length - 1; i > 0; i--) {
      if (weeksProgress[i - 1] >= goalPerWeek) {
        streakCounter++;
      } else {
        break;
      }
    }

    return streakCounter;
  }

  int getBestStreak([DateTime? referenceDate]) {
    final weeksProgress = getAllWeeksProgress(referenceDate);
    if (weeksProgress.isEmpty) return 0;

    int best = 0;
    int current = 0;
    for (final weekCount in weeksProgress) {
      if (weekCount >= goalPerWeek) {
        current++;
        if (current > best) {
          best = current;
        }
      } else {
        current = 0;
      }
    }

    return best;
  }

  int getThisWeekProgress([DateTime? referenceDate]) {
    final allWeeksProgress = getAllWeeksProgress(referenceDate);
    if (allWeeksProgress.isEmpty) return 0;
    return allWeeksProgress.last;
  }

  bool isCompletedOn(DateTime date) =>
      completedDates.any((existing) => DateFunctions.sameDay(existing, date));

  bool isCompletedToday([DateTime? referenceDate]) =>
      isCompletedOn(referenceDate ?? DateTime.now());
}
