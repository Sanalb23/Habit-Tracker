import 'dart:async';
import 'dart:io';
import 'package:features_tour/features_tour.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/data/models/habit_hive_model.dart';
import 'package:habit_tracker/features/habit/data/repositories/hive_habit_repository.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/features/habit/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/notification/data/datasources/flutter_local_notification_data_source.dart';
import 'package:habit_tracker/features/notification/data/repositories/local_notification_repository.dart';
import 'package:habit_tracker/features/notification/domain/repositories/notification_repository.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/providers/notification_provider.dart';
import 'package:habit_tracker/providers/user_provider.dart';
import 'package:habit_tracker/screens/home_screen.dart';
import 'package:habit_tracker/screens/name_input_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = Directory(
    '${(await getApplicationDocumentsDirectory()).path}/habit_tracker/Hive',
  );
  if (!await dir.exists()) await dir.create(recursive: true);

  await Hive.initFlutter(dir.path);

  Hive.registerAdapter(HabitHiveModelAdapter());
  final userBox = await Hive.openBox<dynamic>('userBox');
  final habitsBox = await Hive.openBox<HabitHiveModel>('habitsBox');
  final HabitRepository habitRepository = HiveHabitRepository(
    habitsBox: habitsBox,
  );

  final NotificationRepository notificationRepository =
      LocalNotificationRepository(
        dataSource: FlutterLocalNotificationDataSource(),
      );

  final initialHabits = {
    for (final key in habitRepository.getHabitKeys())
      key: habitRepository.getHabit(key),
  };

  FeaturesTour.setGlobalConfig(
    force: null,
    nextConfig: NextConfig(text: 'Next', textStyle: AppText.primaryTextStyle),
    doneConfig: DoneConfig(text: 'Done', textStyle: AppText.primaryTextStyle),
    skipConfig: SkipConfig(text: 'Skip', textStyle: AppText.primaryTextStyle),
  );

  runApp(
    ProviderScope(
      overrides: [
        userBoxProvider.overrideWithValue(userBox),
        habitRepositoryProvider.overrideWithValue(habitRepository),
        notificationRepositoryProvider.overrideWithValue(
          notificationRepository,
        ),
      ],
      child: const MainApp(),
    ),
  );

  unawaited(_initNotifications(notificationRepository, initialHabits));
}

Future<void> _initNotifications(
  NotificationRepository notificationRepository,
  Map<dynamic, Habit> initialHabits,
) async {
  try {
    await notificationRepository.initialize();
    await notificationRepository.syncAllHabitReminders(initialHabits);
  } catch (error, stackTrace) {
    debugPrint('Failed to initialize notifications: $error\n$stackTrace');
  }
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSeenNameScreen = ref.read(userProvider).hasSeenNameScreen;

    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandPrimary,
        brightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      theme: baseTheme.copyWith(
        textTheme: GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme),
        primaryTextTheme: GoogleFonts.plusJakartaSansTextTheme(
          baseTheme.primaryTextTheme,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radius),
          ),
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: AppColors.background,
          shape: BorderDirectional(
            bottom: BorderSide(width: 1, color: AppColors.borders),
          ),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          },
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.borders, width: 2),
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPrimary,
            foregroundColor: Colors.white12,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(AppStyles.radius)),
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          elevation: 10,
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: Colors.white12,
          shape: CircleBorder(),
        ),
      ),
      home: !hasSeenNameScreen ? const NameInputScreen() : const HomeScreen(),
    );
  }
}
