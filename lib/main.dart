import 'dart:io';

import 'package:flutter/material.dart';

import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/main/home_screen.dart';
import 'package:new_habit_tracker/screens/onboarding/onboarding_screen.dart';

import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = Directory(
    "${(await getApplicationDocumentsDirectory()).path}/Habit_Tracker/Hive",
  );
  if (!await dir.exists()) await dir.create(recursive: true);

  await Hive.initFlutter(dir.path);

  Hive.registerAdapter(HabitModelAdapter());
  Hive.deleteBoxFromDisk('userBox');
  final userBox = await Hive.openBox<dynamic>("userBox");
  final habitsBox = await Hive.openBox<HabitModel>("habitsBox");

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider(userBox: userBox)),
        ChangeNotifierProvider(
          create: (_) => HabitsListProvider(habitsBox: habitsBox),
        ),
      ],
      child: MainApp(showOnBoarding: userBox.get('isFirstLaunch') ?? true),
    ),
  );
}

class MainApp extends StatelessWidget {
  final bool showOnBoarding;
  const MainApp({super.key, required this.showOnBoarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brandPrimary),
      
    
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
            foregroundColor:Colors.white12,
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
      home:showOnBoarding ? const OnBoardingScreen() : const HomeScreen(),
    );
  }
}
