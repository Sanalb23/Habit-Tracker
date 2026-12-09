import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  group('habitsListProvider', () {
    late _InMemoryHabitRepository repository;
    late ProviderContainer container;
    late int notificationCount;

    setUp(() {
      repository = _InMemoryHabitRepository();
      container = ProviderContainer(
        overrides: [habitRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      notificationCount = 0;
      container.listen(habitsListProvider, (_, _) {
        notificationCount++;
      });
    });

    test(
      'adds, edits, toggles, and removes habits via HabitRepository',
      () async {
        final notifier = container.read(habitsListProvider.notifier);
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);

        await notifier.addHabit(initialHabit);
        expect(container.read(habitsListProvider).keys.toList(), [0]);
        expect(container.read(habitsListProvider)[0], initialHabit);
        expect(notificationCount, 1);

        final editedHabit = initialHabit.copyWith(name: 'Read 30 min');
        await notifier.editHabit(0, editedHabit);
        expect(container.read(habitsListProvider)[0], editedHabit);
        expect(notificationCount, 2);

        await notifier.toggleHabitCompleted(0);
        expect(
          container.read(habitsListProvider)[0]!.isCompletedToday(),
          isTrue,
        );
        expect(notificationCount, 3);

        await notifier.removeHabit(0);
        expect(container.read(habitsListProvider), isEmpty);
        expect(notificationCount, 4);
      },
    );
  });
}
