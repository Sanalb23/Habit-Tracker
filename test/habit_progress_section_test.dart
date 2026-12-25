import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/common/functions/habit_progress_helper.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/widgets/habit_progress_section.dart';

void main() {
  group('HabitProgressHelper', () {
    test('dayStatus resolves completed, today, and empty accurately', () {
      final today = DateTime(2026, 12, 15);
      final completed = HabitProgressHelper.normalizeDates([
        DateTime(2026, 12, 14, 18, 30),
      ]);

      expect(
        HabitProgressHelper.dayStatus(
          DateTime(2026, 12, 14),
          completedDays: completed,
          today: today,
        ),
        DayCompletionStatus.completed,
      );
      expect(
        HabitProgressHelper.dayStatus(
          DateTime(2026, 12, 15),
          completedDays: completed,
          today: today,
        ),
        DayCompletionStatus.today,
      );
      expect(
        HabitProgressHelper.dayStatus(
          DateTime(2026, 12, 16),
          completedDays: completed,
          today: today,
        ),
        DayCompletionStatus.empty,
      );

      // Completed takes priority over today.
      final completedToday = HabitProgressHelper.normalizeDates([today]);
      expect(
        HabitProgressHelper.dayStatus(
          today,
          completedDays: completedToday,
          today: today,
        ),
        DayCompletionStatus.completed,
      );
    });

    test('weekDays returns Monday..Sunday for current and previous weeks', () {
      // 2026-12-15 is Tuesday -> Monday is 2026-12-14, Sunday is 2026-12-20.
      final ref = DateTime(2026, 12, 15);

      final currentWeek = HabitProgressHelper.weekDays(ref);
      expect(currentWeek.length, 7);
      expect(currentWeek.first, DateTime(2026, 12, 14));
      expect(currentWeek.last, DateTime(2026, 12, 20));

      final prevWeek = HabitProgressHelper.weekDays(ref, weekOffset: -1);
      expect(prevWeek.first, DateTime(2026, 12, 7));
      expect(prevWeek.last, DateTime(2026, 12, 13));
    });

    test('monthGridDays aligns first day to Monday-start grid', () {
      // December 2026 starts on Tuesday (weekday = 2 -> 1 leading null) and has 31 days.
      final grid = HabitProgressHelper.monthGridDays(2026, 12);
      expect(grid.length % 7, 0);
      expect(grid[0], isNull);
      expect(grid[1], DateTime(2026, 12, 1));
      expect(grid.whereType<DateTime>().length, 31);
      expect(grid.whereType<DateTime>().last, DateTime(2026, 12, 31));
    });

    test('yearWeeks covers Jan 1 through Dec 31 with nulls outside year', () {
      final weeks = HabitProgressHelper.yearWeeks(2026);
      final validDays = weeks
          .expand((week) => week)
          .whereType<DateTime>()
          .toList();

      expect(validDays.length, 365);
      expect(validDays.first, DateTime(2026, 1, 1));
      expect(validDays.last, DateTime(2026, 12, 31));
    });

    test('allTimeWeeks respects minWeeks and expands for older dates', () {
      final today = DateTime(2026, 12, 15);

      final emptyWeeks = HabitProgressHelper.allTimeWeeks(
        const {},
        today,
        minWeeks: 16,
      );
      expect(emptyWeeks.length, 16);

      final olderDates = HabitProgressHelper.normalizeDates([
        DateTime(2026, 1, 5),
      ]);
      final fullWeeks = HabitProgressHelper.allTimeWeeks(
        olderDates,
        today,
        minWeeks: 16,
      );
      expect(fullWeeks.length, greaterThan(40));
      expect(fullWeeks.first.first, DateTime(2026, 1, 5));
      expect(fullWeeks.last.last, DateTime(2026, 12, 20));
    });
  });

  group('HabitProgressSection widget', () {
    testWidgets(
      'navigates weeks backwards/forwards, switches periods, and handles day cell taps',
      (tester) async {
        final referenceDate = DateTime(2026, 12, 15);
        final accent = AppColors.habitColors[0];
        final tappedDates = <DateTime>[];

        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en')],
            path: 'assets/translations',
            fallbackLocale: const Locale('en'),
            startLocale: const Locale('en'),
            saveLocale: false,
            child: Builder(
              builder: (context) => MaterialApp(
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: HabitProgressSection(
                      completedDates: [
                        DateTime(2026, 12, 14), // Mon current week
                        DateTime(2026, 12, 8), // Tue previous week
                      ],
                      accentColor: accent,
                      referenceDate: referenceDate,
                      onDayTap: tappedDates.add,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Current week shows day 15 (today) and 1 check icon for Dec 14.
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('1 day'), findsOneWidget);

        // Week view: tap today (Dec 15) and future day (Dec 16).
        await tester.tap(find.text('15'));
        await tester.tap(find.text('16'));
        expect(tappedDates, [DateTime(2026, 12, 15)]);
        tappedDates.clear();

        // Next button is disabled on current week.
        final nextBtn = tester.widget<IconButton>(
          find.byKey(const Key('progress_next_button')),
        );
        expect(nextBtn.onPressed, isNull);

        // Go back one week: Dec 7..13 (Dec 8 is completed -> 1 check, day 7 visible).
        await tester.tap(find.byKey(const Key('progress_prev_button')));
        await tester.pumpAndSettle();
        expect(find.text('7'), findsOneWidget);
        expect(find.byIcon(Icons.check), findsOneWidget);

        // Next button is now enabled; tapping returns to current week.
        await tester.tap(find.byKey(const Key('progress_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('15'), findsOneWidget);

        // Switch to Month view -> shows day 31 of December 2026 and 2 completed days.
        await tester.tap(find.text('Month'));
        await tester.pumpAndSettle();
        expect(find.text('31'), findsOneWidget);
        expect(find.text('2 days'), findsOneWidget);

        // Month view: tap past day (Dec 10) and future day (Dec 20).
        await tester.tap(find.text('10'));
        await tester.tap(find.text('20'));
        expect(tappedDates, [DateTime(2026, 12, 10)]);
        tappedDates.clear();

        // Switch to Year view -> shows '2026'.
        await tester.tap(find.text('Year'));
        await tester.pumpAndSettle();
        expect(find.text('2026'), findsOneWidget);

        // Year view: tap past heatmap cell (Dec 14) and future cell (Dec 16).
        await tester.tap(find.byKey(const Key('heatmap_cell_2026_12_14')));
        await tester.tap(find.byKey(const Key('heatmap_cell_2026_12_16')));
        expect(tappedDates, [DateTime(2026, 12, 14)]);
        tappedDates.clear();

        // Go back one year -> shows '2025' and 0 completed days.
        await tester.tap(find.byKey(const Key('progress_prev_button')));
        await tester.pumpAndSettle();
        expect(find.text('2025'), findsOneWidget);
        expect(find.text('0 days'), findsOneWidget);

        // Switch to All-time view -> hides navigation arrows and shows total count.
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('progress_prev_button')), findsNothing);
        expect(find.byKey(const Key('progress_next_button')), findsNothing);
        expect(find.text('2 days'), findsOneWidget);

        // All-time view: tap past heatmap cell (Dec 13) and future cell (Dec 16).
        await tester.tap(find.byKey(const Key('heatmap_cell_2026_12_13')));
        await tester.tap(find.byKey(const Key('heatmap_cell_2026_12_16')));
        expect(tappedDates, [DateTime(2026, 12, 13)]);
      },
    );
  });
}
