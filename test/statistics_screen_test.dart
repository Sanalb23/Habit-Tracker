import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/notification/domain/repositories/notification_repository.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/providers/notification_provider.dart';
import 'package:habit_tracker/providers/user_provider.dart';
import 'package:habit_tracker/screens/main_shell_screen.dart';
import 'package:habit_tracker/screens/statistics_screen.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockHabitRepository extends Mock implements HabitRepository {}

class _MockNotificationRepository extends Mock
    implements NotificationRepository {}

class _MockUserBox extends Mock implements Box<dynamic> {}

void main() {
  setUp(() {
    rootBundle.clear();
  });

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Widget buildTestApp({
    required Widget child,
    required HabitRepository habitRepository,
    required NotificationRepository notificationRepository,
    required Box<dynamic> userBox,
    required DateTime fixedNow,
  }) {
    return EasyLocalization(
      supportedLocales: const [Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(habitRepository),
          notificationRepositoryProvider.overrideWithValue(
            notificationRepository,
          ),
          userBoxProvider.overrideWithValue(userBox),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: child,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'StatisticsScreen renders metrics, flame icon, no settings button, and no weekly chart',
    (tester) async {
      final habitRepo = _MockHabitRepository();
      final notifRepo = _MockNotificationRepository();
      final userBox = _MockUserBox();
      final fixedNow = DateTime(2026, 12, 26);

      final habit1 = Habit(
        name: 'Drink water',
        colorSelected: 0,
        iconSelected: 7,
        goalPerWeek: 5,
        completedDates: [
          DateTime(2026, 12, 21),
          DateTime(2026, 12, 22),
          DateTime(2026, 12, 23),
          DateTime(2026, 12, 24),
          DateTime(2026, 12, 26),
        ],
      );
      final habit2 = Habit(
        name: 'Read',
        colorSelected: 3,
        iconSelected: 2,
        goalPerWeek: 4,
        completedDates: [DateTime(2026, 12, 21), DateTime(2026, 12, 22)],
      );

      when(() => habitRepo.getHabitKeys()).thenReturn([0, 1]);
      when(() => habitRepo.getHabit(0)).thenReturn(habit1);
      when(() => habitRepo.getHabit(1)).thenReturn(habit2);

      await tester.pumpWidget(
        buildTestApp(
          child: const StatisticsScreen(),
          habitRepository: habitRepo,
          notificationRepository: notifRepo,
          userBox: userBox,
          fixedNow: fixedNow,
        ),
      );
      await pumpFrames(tester);

      expect(find.text('Statistics'), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsNothing);

      expect(find.text('Completed today'), findsOneWidget);
      expect(find.text('1/2', findRichText: true), findsOneWidget);

      // (5/5 + 2/4) / 2 = (1.0 + 0.5) / 2 = 75%
      expect(find.text('Weekly compliance'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      expect(find.text('BEST STREAK'), findsOneWidget);
      expect(find.text('wk'), findsOneWidget);

      expect(find.text('PERFORMANCE BY HABIT'), findsOneWidget);
      expect(find.text('Drink water'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
      expect(find.text('2/4'), findsOneWidget);

      // Consistent flame icon used instead of bolt
      expect(
        find.byIcon(Icons.local_fire_department_outlined),
        findsNWidgets(2),
      );
      expect(find.byIcon(Icons.bolt_rounded), findsNothing);

      // Weekly chart excluded in this phase
      expect(find.textContaining('ACTIVITY'), findsNothing);
    },
  );

  testWidgets('MainShellScreen switches between Home and Statistics tabs', (
    tester,
  ) async {
    final habitRepo = _MockHabitRepository();
    final notifRepo = _MockNotificationRepository();
    final userBox = _MockUserBox();
    final fixedNow = DateTime(2026, 12, 26);

    when(() => habitRepo.getHabitKeys()).thenReturn([]);
    when(() => userBox.get('name')).thenReturn('Santa');
    when(() => userBox.get('hasSeenNameScreen')).thenReturn(true);
    when(() => userBox.get('hasSeenTutorial')).thenReturn(true);

    await tester.pumpWidget(
      buildTestApp(
        child: const MainShellScreen(),
        habitRepository: habitRepo,
        notificationRepository: notifRepo,
        userBox: userBox,
        fixedNow: fixedNow,
      ),
    );
    await pumpFrames(tester);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Statistics'),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('BEST STREAK'), findsOneWidget);
    expect(find.text('PERFORMANCE BY HABIT'), findsOneWidget);
  });
}
