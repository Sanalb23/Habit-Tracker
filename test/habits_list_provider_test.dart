import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';

class _InMemoryHabitRepository implements HabitRepository {
  final Map<int, Habit> _storage = {};
  int _nextKey = 0;

  @override
  List<dynamic> getHabitKeys() => _storage.keys.toList();

  @override
  Habit getHabit(dynamic key) => _storage[key]!;

  @override
  Future<void> addHabit(Habit habit) async {
    _storage[_nextKey++] = habit;
  }

  @override
  Future<void> updateHabit(dynamic key, Habit habit) async {
    _storage[key as int] = habit;
  }

  @override
  Future<void> deleteHabit(dynamic key) async {
    _storage.remove(key);
  }
}

void main() {
  group('HabitsListProvider', () {
    late _InMemoryHabitRepository repository;
    late HabitsListProvider provider;
    late int notificationCount;

    setUp(() {
      repository = _InMemoryHabitRepository();
      provider = HabitsListProvider(habitRepository: repository);
      notificationCount = 0;
      provider.addListener(() => notificationCount++);
    });

    test('adds, edits, toggles, and removes habits via HabitRepository', () async {
      const initialHabit = Habit(name: 'Read', goalPerWeek: 3);

      await provider.addHabit(initialHabit);
      expect(provider.habitKeys(), [0]);
      expect(provider.getHabit(0), initialHabit);
      expect(notificationCount, 1);

      final editedHabit = initialHabit.copyWith(name: 'Read 30 min');
      await provider.editHabit(0, editedHabit);
      expect(provider.getHabit(0), editedHabit);
      expect(notificationCount, 2);

      await provider.toggleHabitCompleted(0);
      expect(provider.getHabit(0).isCompletedToday(), isTrue);
      expect(notificationCount, 3);

      await provider.removeHabit(0);
      expect(provider.habitKeys(), isEmpty);
      expect(notificationCount, 4);
    });
  });
}
