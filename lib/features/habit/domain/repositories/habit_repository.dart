import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

abstract interface class HabitRepository {
  List<dynamic> getHabitKeys();

  Habit getHabit(dynamic key);

  Future<dynamic> addHabit(Habit habit);

  Future<void> updateHabit(dynamic key, Habit habit);

  Future<void> deleteHabit(dynamic key);
}
