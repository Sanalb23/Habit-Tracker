import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  throw UnimplementedError('habitRepositoryProvider must be overridden');
});

class HabitsListNotifier extends Notifier<Map<dynamic, Habit>> {
  HabitRepository get _habitRepository => ref.read(habitRepositoryProvider);

  @override
  Map<dynamic, Habit> build() {
    return _loadHabits();
  }

  Map<dynamic, Habit> _loadHabits() {
    final keys = _habitRepository.getHabitKeys();
    return Map<dynamic, Habit>.unmodifiable({
      for (final key in keys) key: _habitRepository.getHabit(key),
    });
  }

  Future<void> addHabit(Habit habit) async {
    await _habitRepository.addHabit(habit);
    state = _loadHabits();
  }

  Future<void> removeHabit(dynamic key) async {
    await _habitRepository.deleteHabit(key);
    state = _loadHabits();
  }

  Future<void> editHabit(dynamic key, Habit habit) async {
    await _habitRepository.updateHabit(key, habit);
    state = _loadHabits();
  }

  Future<void> toggleHabitCompleted(dynamic habitKey) async {
    final currentHabit = state[habitKey] ?? _habitRepository.getHabit(habitKey);
    final updatedHabit = currentHabit.toggleCompleted();
    await _habitRepository.updateHabit(habitKey, updatedHabit);
    state = _loadHabits();
  }
}

final habitsListProvider =
    NotifierProvider<HabitsListNotifier, Map<dynamic, Habit>>(
      HabitsListNotifier.new,
    );
