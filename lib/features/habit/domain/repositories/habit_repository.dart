import 'package:habit_tracker/features/habit/domain/entities/habit.dart';

abstract interface class HabitRepository {
  List<dynamic> getHabitKeys();

  Habit getHabit(dynamic key);

  Future<void> addHabit(Habit habit);

  Future<void> updateHabit(dynamic key, Habit habit);

  Future<void> deleteHabit(dynamic key);
}
