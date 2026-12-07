import 'package:habit_tracker/features/habit/data/mappers/habit_mapper.dart';
import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:hive/hive.dart';

class HiveHabitRepository implements HabitRepository {
  final Box<HabitHiveModel> _habitsBox;

  HiveHabitRepository({required Box<HabitHiveModel> habitsBox})
    : _habitsBox = habitsBox;

  @override
  List<dynamic> getHabitKeys() => _habitsBox.keys.toList();

  @override
  Habit getHabit(dynamic key) => _habitsBox.get(key)!.toDomain();

  @override
  Future<void> addHabit(Habit habit) async {
    await _habitsBox.add(habit.toHiveModel());
  }

  @override
  Future<void> updateHabit(dynamic key, Habit habit) async {
    await _habitsBox.put(key, habit.toHiveModel());
  }

  @override
  Future<void> deleteHabit(dynamic key) async {
    await _habitsBox.delete(key);
  }
}
