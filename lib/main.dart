import 'dart:io';
import 'package:features_tour/features_tour.dart';
import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/home_screen.dart';
import 'package:new_habit_tracker/screens/name_input_screen.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = Directory(
    '${(await getApplicationDocumentsDirectory()).path}/Habit_Tracker/Hive',
  );
  if (!await dir.exists()) await dir.create(recursive: true);

  await Hive.initFlutter(dir.path);

  Hive.registerAdapter(HabitModelAdapter());
  //Hive.deleteBoxFromDisk('userBox');
  //Hive.deleteBoxFromDisk('habitsBox');
  final userBox = await Hive.openBox<dynamic>('userBox');
  final habitsBox = await Hive.openBox<HabitModel>('habitsBox');

  FeaturesTour.setGlobalConfig(
    force: null,
    nextConfig: NextConfig(text: 'Next', textStyle: AppText.primaryTextStyle),
    doneConfig: DoneConfig(text: 'Done', textStyle: AppText.primaryTextStyle),
    skipConfig: SkipConfig(text: 'Skip', textStyle: AppText.primaryTextStyle),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider(userBox: userBox)),
        ChangeNotifierProvider(
          create: (_) => HabitsListProvider(habitsBox: habitsBox),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final hasSeenNameScreen = context.read<UserProvider>().hasSeenNameScreen();

    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brandPrimary),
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
