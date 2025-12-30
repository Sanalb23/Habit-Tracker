import 'package:hive_flutter/hive_flutter.dart';
import 'package:new_habit_tracker/common/functions/date_functions.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 1)
class HabitModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String description;

  @HiveField(2)
  int colorSelected;

  @HiveField(3)
  int iconSelected;

  @HiveField(4)
  int goalPerWeek;

  @HiveField(5)
  List<DateTime> completedDates = [];

  HabitModel({
    this.name = "",
    this.description = "",
    this.colorSelected = 0,
    this.iconSelected = 0,
    this.goalPerWeek = 1,
  });

  void toggleCompleted() {
    if (!isCompletedToday()) {
      addDate();
    } else {
      completedDates.removeWhere(
        (x) => DateFunctions.sameDay(x, DateTime.now()),
      );
    }

    save();
  }

  void addDate() {
    final todayNormalized = DateFunctions.normalizeDate(DateTime.now());

    final exists = completedDates.any(
      (x) => DateFunctions.sameDay(todayNormalized, x),
    );

    if (!exists) {
      completedDates.add(todayNormalized);
    }
  }

  List<int> getAllWeeksProgress() {
    if (completedDates.isEmpty) return [];
    final List<DateTime> completedWeeksStartOfWeeks = completedDates
        .map(DateFunctions.startOfWeek)
        .toList();

    final Set<DateTime> weeksSet = completedWeeksStartOfWeeks.toSet();
    List<int> weeksProgress = [];

    DateTime? last;
    for (var curr in weeksSet) {
      if (last != null) {
        int weeksDifference = DateFunctions.weeksOfDifference(curr, last);

        if (weeksDifference > 1) {
          List<int> weeksPassed = List.filled(weeksDifference - 1, 0);

          weeksProgress.addAll(weeksPassed);
        }
      }
      weeksProgress.add(
        completedWeeksStartOfWeeks.where((x) => x == curr).length,
      );

      last = curr;
    }

    final DateTime todayStartOfWeek = DateFunctions.startOfWeek(DateTime.now());

    if (weeksSet.last.isBefore(todayStartOfWeek)) {
      int weeksDifference = DateFunctions.weeksOfDifference(
        todayStartOfWeek,
        weeksSet.last,
      );

      if (weeksDifference > 0) {
        List<int> weeksPassed = List.filled(weeksDifference, 0);

        weeksProgress.addAll(weeksPassed);
      }
    }

    return weeksProgress;
  }

  int getCurrentStreak() {
    final weeksProgress = getAllWeeksProgress();
    if (weeksProgress.isEmpty) return 0;

    int streakCounter = getThisWeekProgress() >= goalPerWeek ? 1 : 0;

    for (var i = weeksProgress.length - 1; i > 0; i--) {
      if (weeksProgress[i - 1] >= goalPerWeek) {
        streakCounter++;
      } else {
        break;
      }
    }

    return streakCounter;
  }

  int getThisWeekProgress() {
    final allWeeksProgress = getAllWeeksProgress();
    if (allWeeksProgress.isEmpty) return 0;
    return allWeeksProgress.last;
  }

  bool isCompletedToday() =>
      completedDates.any((x) => DateFunctions.sameDay(x, DateTime.now()));
}
