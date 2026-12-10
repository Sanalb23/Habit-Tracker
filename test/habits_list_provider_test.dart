import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const Habit());
  });

  group('habitsListProvider', () {
    late MockHabitRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = MockHabitRepository();
      when(() => repository.getHabitKeys()).thenReturn([]);

      container = ProviderContainer(
        overrides: [habitRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
    });

    test('loads initial habits from HabitRepository on build', () {
      const readHabit = Habit(name: 'Read', goalPerWeek: 3);
      const runHabit = Habit(name: 'Run', goalPerWeek: 5);

      when(() => repository.getHabitKeys()).thenReturn([0, 1]);
      when(() => repository.getHabit(0)).thenReturn(readHabit);
      when(() => repository.getHabit(1)).thenReturn(runHabit);

      final habits = container.read(habitsListProvider);

      expect(habits, {0: readHabit, 1: runHabit});
      verify(() => repository.getHabitKeys()).called(1);
      verify(() => repository.getHabit(0)).called(1);
      verify(() => repository.getHabit(1)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('addHabit delegates to repository and reloads state', () async {
      const habit = Habit(name: 'Read', goalPerWeek: 3);
      var notificationCount = 0;

      container.listen(habitsListProvider, (_, _) {
        notificationCount++;
      });

      when(() => repository.addHabit(habit)).thenAnswer((_) async {
        when(() => repository.getHabitKeys()).thenReturn([0]);
        when(() => repository.getHabit(0)).thenReturn(habit);
      });

      await container.read(habitsListProvider.notifier).addHabit(habit);

      expect(container.read(habitsListProvider), {0: habit});
      expect(notificationCount, 1);
      verify(() => repository.addHabit(habit)).called(1);
    });

    test('editHabit delegates to repository and reloads state', () async {
      const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
      final editedHabit = initialHabit.copyWith(name: 'Read 30 min');
      var notificationCount = 0;

      when(() => repository.getHabitKeys()).thenReturn([0]);
      when(() => repository.getHabit(0)).thenReturn(initialHabit);

      container.listen(habitsListProvider, (_, _) {
        notificationCount++;
      });

      when(() => repository.updateHabit(0, editedHabit)).thenAnswer((_) async {
        when(() => repository.getHabit(0)).thenReturn(editedHabit);
      });

      await container
          .read(habitsListProvider.notifier)
          .editHabit(0, editedHabit);

      expect(container.read(habitsListProvider), {0: editedHabit});
      expect(notificationCount, 1);
      verify(() => repository.updateHabit(0, editedHabit)).called(1);
    });

    test('editHabit delegates to repository and reloads state', () async {
      const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
      final editedHabit = initialHabit.copyWith(name: 'Read 30 min');
      var notificationCount = 0;

      when(() => repository.getHabitKeys()).thenReturn([0]);
      when(() => repository.getHabit(0)).thenReturn(initialHabit);

      container.listen(habitsListProvider, (_, _) {
        notificationCount++;
      });

      when(() => repository.updateHabit(0, editedHabit)).thenAnswer((_) async {
        when(() => repository.getHabit(0)).thenReturn(editedHabit);
      });

      await container
          .read(habitsListProvider.notifier)
          .editHabit(0, editedHabit);

      expect(container.read(habitsListProvider), {0: editedHabit});
      expect(notificationCount, 1);
      verify(() => repository.updateHabit(0, editedHabit)).called(1);
    });

    test(
      'toggleHabitCompleted updates habit via repository and reloads state',
      () async {
        const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
        var notificationCount = 0;

        when(() => repository.getHabitKeys()).thenReturn([0]);
        when(() => repository.getHabit(0)).thenReturn(initialHabit);

        container.listen(habitsListProvider, (_, _) {
          notificationCount++;
        });

        when(() => repository.updateHabit(0, any())).thenAnswer((
          invocation,
        ) async {
          final updated = invocation.positionalArguments[1] as Habit;
          when(() => repository.getHabit(0)).thenReturn(updated);
        });

        await container
            .read(habitsListProvider.notifier)
            .toggleHabitCompleted(0);

        final updatedState = container.read(habitsListProvider);
        expect(updatedState[0]!.isCompletedToday(), isTrue);
        expect(notificationCount, 1);

        final captured =
            verify(
                  () => repository.updateHabit(0, captureAny()),
                ).captured.single
                as Habit;
        expect(captured.name, initialHabit.name);
        expect(captured.isCompletedToday(), isTrue);
      },
    );

    test('removeHabit delegates to repository and reloads state', () async {
      const initialHabit = Habit(name: 'Read', goalPerWeek: 3);
      var notificationCount = 0;

      when(() => repository.getHabitKeys()).thenReturn([0]);
      when(() => repository.getHabit(0)).thenReturn(initialHabit);

      container.listen(habitsListProvider, (_, _) {
        notificationCount++;
      });

      when(() => repository.deleteHabit(0)).thenAnswer((_) async {
        when(() => repository.getHabitKeys()).thenReturn([]);
      });

      await container.read(habitsListProvider.notifier).removeHabit(0);

      expect(container.read(habitsListProvider), isEmpty);
      expect(notificationCount, 1);
      verify(() => repository.deleteHabit(0)).called(1);
    });
  });
}
