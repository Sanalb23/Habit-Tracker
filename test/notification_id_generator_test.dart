import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/notification/domain/services/notification_id_generator.dart';

void main() {
  group('NotificationIdGenerator', () {
    const generator = NotificationIdGenerator();

    test('returns deterministic IDs for the same habit key and weekday', () {
      final first = generator.forHabitWeekday(42, DateTime.monday);
      final second = generator.forHabitWeekday(42, DateTime.monday);
      final stringFirst = generator.forHabitWeekday(
        'habit-abc',
        DateTime.friday,
      );
      final stringSecond = generator.forHabitWeekday(
        'habit-abc',
        DateTime.friday,
      );

      expect(first, equals(second));
      expect(stringFirst, equals(stringSecond));
    });

    test(
      'returns distinct IDs across weekdays and across different habit keys',
      () {
        final habit1Ids = generator.allForHabit(1);
        final habit2Ids = generator.allForHabit(2);
        final stringKeyIds = generator.allForHabit('habit-a');

        expect(habit1Ids.length, 7);
        expect(habit1Ids.toSet().length, 7);
        expect(habit1Ids.toSet().intersection(habit2Ids.toSet()), isEmpty);
        expect(habit1Ids.toSet().intersection(stringKeyIds.toSet()), isEmpty);
      },
    );

    test('always produces non-negative 32-bit signed integers', () {
      const maxSigned32Bit = 0x7fffffff;
      final keys = <dynamic>[0, 1, 999999, -5, 'read', 'exercise-daily', ''];

      for (final key in keys) {
        for (final id in generator.allForHabit(key)) {
          expect(id, greaterThanOrEqualTo(0));
          expect(id, lessThanOrEqualTo(maxSigned32Bit));
        }
      }
    });

    test('throws RangeError for invalid weekday values', () {
      expect(() => generator.forHabitWeekday(1, 0), throwsRangeError);
      expect(() => generator.forHabitWeekday(1, 8), throwsRangeError);
    });
  });
}
