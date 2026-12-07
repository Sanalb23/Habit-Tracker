import 'package:flutter/foundation.dart';
import 'package:habit_tracker/features/habit/data/mappers/habit_mapper.dart';
import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:hive/hive.dart';

class HabitsListProvider extends ChangeNotifier {
  final Box<HabitHiveModel> habitsBox;

  HabitsListProvider({required this.habitsBox});

  void addHabit(Habit habit) {
    habitsBox.add(habit.toHiveModel());

    notifyListeners();
  }

  void removeHabit(dynamic key) {
    habitsBox.delete(key);

    notifyListeners();
  }

  void editHabit(dynamic key, Habit habit) {
    habitsBox.put(key, habit.toHiveModel());

    notifyListeners();
  }

  void toggleHabitCompleted(dynamic habitKey) {
    final updatedHabit = getHabit(habitKey).toggleCompleted();
    habitsBox.put(habitKey, updatedHabit.toHiveModel());

    notifyListeners();
  }

  List<dynamic> habitKeys() => habitsBox.keys.toList();

  Habit getHabit(dynamic key) => habitsBox.get(key)!.toDomain();
}
