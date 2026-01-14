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

  HabitModel getHabit(dynamic key) => habitsBox.get(key)!;

  List<HabitEntry> get habits => habitsBox.keys
      .map((key) => HabitEntry(key, habitsBox.get(key)!))
      .toList();
}

//* hacer que la ui solo acceda a la key del habitentry ybusque el habitmodel con esa key
class HabitEntry {
  final dynamic key;
  final HabitModel habit;

  HabitEntry(this.key, this.habit);
}
