import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_gradient_animation_text/flutter_gradient_animation_text.dart';
import 'package:new_habit_tracker/common/functions/date_functions.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/custom_animations.dart';
import 'package:new_habit_tracker/common/styles/habit_icons.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/screens/edit_habit_screen.dart';

class HabitDetailsScreen extends StatefulWidget {
  final HabitEntry habitEntry;
  const HabitDetailsScreen({super.key, required this.habitEntry});

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final _habit = widget.habitEntry.habit;
    final _currentStreak = _habit.getCurrentStreak();
    final _completedToday = _habit.isCompletedToday();

    var _weeksText = Text(
      '$_currentStreak weeks',
      style: AppText.primaryTextStyle,
    );
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text("Habit details", style: AppText.titleTextStyle),
            Spacer(),
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      EditHabitScreen(habitEntry: widget.habitEntry),
                ),
              ),
              icon: Icon(Icons.edit, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: AppStyles.paddingAll,
        child: SizedBox.expand(
          child: Column(
            spacing: AppStyles.padding,
            children: [
              Column(
                spacing: 8,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.habitColors[_habit.colorSelected],
                      borderRadius: BorderRadius.circular(AppStyles.radius * 2),
                    ),
                    child: Icon(
                      HabitIcons.icons[_habit.iconSelected],
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  Text(_habit.name, style: AppText.titleTextStyle),
                  Text(_habit.description, style: AppText.secondaryTextStyle),
                ],
              ),
              Container(
                width: double.infinity,
                padding: AppStyles.paddingAll * 1.5,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppStyles.radius),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      spacing: 5,
                      children: [
                        Text(
                          "Weekly streak",
                          style: AppText.secondaryTextStyle,
                        ),
                        Row(
                          spacing: 12,
                          children: _currentStreak > 0
                              ? [
                                  const Icon(
                                    Icons.local_fire_department_sharp,
                                    size: AppStyles.iconsSize,
                                    color: Colors.amberAccent,
                                  ).animate(
                                    effects: [
                                      CustomAnimations.quickScale,
                                      ShimmerEffect(
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                  GradientAnimationText(
                                    text: _weeksText,
                                    colors: AppColors.goldenGradient,
                                    duration: const Duration(seconds: 3),
                                  ).animate(
                                    effects: [CustomAnimations.quickScale],
                                  ),
                                ]
                              : [
                                  const Icon(
                                    Icons.local_fire_department,
                                    size: AppStyles.iconsSize,
                                    color: AppColors.borders,
                                  ),
                                  _weeksText,
                                ],
                        ),
                      ],
                    ),

                    Column(
                      spacing: 5,
                      children: [
                        Text("Goal", style: AppText.secondaryTextStyle),
                        Text(
                          "${_habit.goalPerWeek.toString()} days/wk",
                          style: AppText.primaryTextStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppStyles.radius),
                ),
                width: double.infinity,
                padding: AppStyles.paddingAll * 1.5,
                child: Column(
                  spacing: AppStyles.padding,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Weekly progress", style: AppText.secondaryTextStyle),

                    WeekDaysCircles(
                      completedDates: _habit.completedDates,
                      habitColor: _habit.colorSelected,
                    ),
                  ],
                ),
              ),
              Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _completedToday
                        ? Color.lerp(
                            AppColors.habitColors[_habit.colorSelected],
                            Colors.black,
                            0.1,
                          )
                        : AppColors.habitColors[_habit.colorSelected],
                  ),
                  onPressed: () => setState(() {
                    _habit.toggleCompleted();
                  }),
                  child: Padding(
                    padding: AppStyles.paddingAll,
                    child: _completedToday
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: AppStyles.padding,
                            children: [
                              Text("Completed", style: AppText.titleTextStyle),
                              Icon(
                                Icons.check,
                                color: Colors.white,
                                size: AppStyles.iconsSize,
                              ),
                            ],
                          )
                        : Text(
                            "Mark as completed today",
                            style: AppText.titleTextStyle,
                            textAlign: TextAlign.center,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WeekDaysCircles extends StatelessWidget {
  final List<DateTime> completedDates;
  final int habitColor;
  const WeekDaysCircles({
    super.key,
    required this.completedDates,
    required this.habitColor,
  });

  List<DateTime> thisWeek() {
    final today = DateTime.now();

    final weekday = today.weekday;

    final monday = today.subtract(Duration(days: weekday - 1));

    List<DateTime> week = List.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    return week;
  }

  Color? circleColor(int val) {
    switch (val) {
      case 0:
        return AppColors.background;
      case 1:
        return AppColors.habitColors[habitColor];
      case 2:
        return AppColors.borders;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final week = thisWeek();

    final circles = week.map((day) {
      if (completedDates.any((d) => DateFunctions.sameDay(d, day))) {
        return 1;
      } else if (DateFunctions.sameDay(day, DateTime.now())) {
        return 2;
      } else {
        return 0;
      }
    }).toList();

    final weekLetters = ["M", "T", "W", "T", "F", "S", "S"];

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,

        children: List.generate(7, (i) {
          final state = circles[i];

          return Column(
            children: [
              Text(weekLetters[i], style: AppText.tertiaryTextStyle),
              Stack(
                alignment: AlignmentGeometry.center,
                children: [
                  Icon(Icons.circle, color: circleColor(state), size: 32),
                  if (state == 1) Icon(Icons.check, color: Colors.white),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
