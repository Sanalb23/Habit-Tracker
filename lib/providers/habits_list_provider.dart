import 'package:flutter/foundation.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';

class HabitsListProvider extends ChangeNotifier {
  final HabitRepository _habitRepository;

  HabitsListProvider({required HabitRepository habitRepository})
    : _habitRepository = habitRepository;

  Future<void> addHabit(Habit habit) async {
    await _habitRepository.addHabit(habit);

    notifyListeners();
  }

  Future<void> removeHabit(dynamic key) async {
    await _habitRepository.deleteHabit(key);

    notifyListeners();
  }

  Future<void> editHabit(dynamic key, Habit habit) async {
    await _habitRepository.updateHabit(key, habit);

    notifyListeners();
  }

  Future<void> toggleHabitCompleted(dynamic habitKey) async {
    final updatedHabit = getHabit(habitKey).toggleCompleted();
    await _habitRepository.updateHabit(habitKey, updatedHabit);

    notifyListeners();
  }

  List<dynamic> habitKeys() => _habitRepository.getHabitKeys();

  Habit getHabit(dynamic key) => _habitRepository.getHabit(key);
}
