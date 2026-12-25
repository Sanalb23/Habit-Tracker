import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/notification/domain/repositories/notification_repository.dart';
import 'package:habit_tracker/providers/notification_provider.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  throw UnimplementedError('habitRepositoryProvider must be overridden');
});

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class HabitsListNotifier extends Notifier<Map<dynamic, Habit>> {
  HabitRepository get _habitRepository => ref.read(habitRepositoryProvider);
  NotificationRepository get _notificationRepository =>
      ref.read(notificationRepositoryProvider);
  DateTime _now() => ref.read(clockProvider)();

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
    final now = _now();
    final key = await _habitRepository.addHabit(habit);
    if (key != null && habit.reminder.isActive) {
      await _notificationRepository.syncHabitReminders(key, habit, now: now);
    }
    state = _loadHabits();
  }

  Future<void> removeHabit(dynamic key) async {
    await _habitRepository.deleteHabit(key);
    await _notificationRepository.cancelHabitReminders(key);
    state = _loadHabits();
  }

  Future<void> editHabit(dynamic key, Habit habit) async {
    final now = _now();
    await _habitRepository.updateHabit(key, habit);
    await _notificationRepository.syncHabitReminders(key, habit, now: now);
    state = _loadHabits();
  }

  Future<void> toggleHabitCompleted(dynamic habitKey, {DateTime? date}) async {
    final now = _now();
    final targetDate = date ?? now;
    final currentHabit = state[habitKey] ?? _habitRepository.getHabit(habitKey);
    final updatedHabit = currentHabit.toggleCompleted(targetDate);
    await _habitRepository.updateHabit(habitKey, updatedHabit);
    await _notificationRepository.syncHabitReminders(
      habitKey,
      updatedHabit,
      now: now,
    );
    state = _loadHabits();
  }
}

final habitsListProvider =
    NotifierProvider<HabitsListNotifier, Map<dynamic, Habit>>(
      HabitsListNotifier.new,
    );
