import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

extension HabitHiveModelMapper on HabitHiveModel {
  Habit toDomain() {
    return Habit(
      name: name,
      description: description,
      colorSelected: colorSelected,
      iconSelected: iconSelected,
      goalPerWeek: goalPerWeek,
      completedDates: List<DateTime>.from(completedDates),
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
    );
  }
}
