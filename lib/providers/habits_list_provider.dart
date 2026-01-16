import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';

class HabitsListProvider extends ChangeNotifier {
  final Box<HabitModel> habitsBox;
  HabitsListProvider({required this.habitsBox});
  void addHabit(HabitModel habit) {
    habitsBox.add(habit);

    notifyListeners();
  }

  void removeHabit(dynamic key) {
    habitsBox.delete(key);

    notifyListeners();
  }

  void editHabit(dynamic key, HabitModel habit) {
    habitsBox.put(key, habit);

    notifyListeners();
  }

  void toggleHabitCompleted(dynamic habitKey) {
    habitsBox.get(habitKey)!.toggleCompleted();

    notifyListeners();
  }

  List<dynamic> habitKeys() => habitsBox.keys.toList();

  HabitModel getHabit(dynamic key) => habitsBox.get(key)!;
}
