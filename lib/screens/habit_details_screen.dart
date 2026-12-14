import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_gradient_animation_text/flutter_gradient_animation_text.dart';
import 'package:habit_tracker/common/functions/date_functions.dart';
import 'package:habit_tracker/common/styles/page_transitions.dart';
import 'package:habit_tracker/common/styles/app_animations.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/common/styles/habit_icons.dart';
import 'package:habit_tracker/common/styles/utility_widgets.dart';
import 'package:habit_tracker/common/styles/widgets/animated_gradients.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/screens/edit_habit_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HabitDetailsScreen extends ConsumerWidget {
  final dynamic habitKey;
  const HabitDetailsScreen({super.key, required this.habitKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(
      habitsListProvider.select((habits) => habits[habitKey]),
    );
    if (habit == null) return const SizedBox.shrink();

    final currentStreak = habit.getCurrentStreak();
    final completedToday = habit.isCompletedToday();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('habit_details.title'.tr(), style: AppText.titleTextStyle),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              PageTransitions.sizePageTransition(
                EditHabitScreen(habitKey: habitKey),
              ),
            ),
            icon: const Icon(Icons.edit, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: Padding(
        padding: AppStyles.paddingAll,
        child: SizedBox.expand(
          child: Column(
            spacing: AppStyles.padding,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: AppStyles.padding,
                    children: [
                      _HabitInfo(habit: habit),
                      _StreakInfo(currentStreak: currentStreak, habit: habit),
                      _WeekInfo(habit: habit),
                      if (habit.reminder.isActive) _ReminderInfo(habit: habit),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: completedToday
                        ? Color.lerp(
                            AppColors.habitColors[habit.colorSelected],
                            Colors.black,
                            0.1,
                          )
                        : AppColors.habitColors[habit.colorSelected],
                  ),
                  onPressed: () => ref
                      .read(habitsListProvider.notifier)
                      .toggleHabitCompleted(habitKey),
                  child: Padding(
                    padding: AppStyles.paddingAll,
                    child: completedToday
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: AppStyles.padding,
                            children: [
                              Text(
                                'habit_details.completed'.tr(),
                                style: AppText.titleTextStyle,
                              ),
                              Icon(
                                Icons.check,
                                color: Colors.white,
                                size: AppStyles.iconsSize,
                              ),
                            ],
                          )
                        : Text(
                            'habit_details.mark_completed'.tr(),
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

class _ReminderInfo extends StatelessWidget {
  const _ReminderInfo({required this.habit});

  static const Map<int, String> _weekdayLabelKeys = {
    DateTime.monday: 'weekdays.short.mon',
    DateTime.tuesday: 'weekdays.short.tue',
    DateTime.wednesday: 'weekdays.short.wed',
    DateTime.thursday: 'weekdays.short.thu',
    DateTime.friday: 'weekdays.short.fri',
    DateTime.saturday: 'weekdays.short.sat',
    DateTime.sunday: 'weekdays.short.sun',
  };

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final reminder = habit.reminder;
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: reminder.hour, minute: reminder.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final daysSummary = reminder.sortedWeekdays
        .map((day) => _weekdayLabelKeys[day]!.tr())
        .join(', ');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      width: double.infinity,
      padding: AppStyles.paddingAll * 1.5,
      child: Row(
        spacing: AppStyles.padding,
        children: [
          Icon(
            Icons.notifications_active_outlined,
            color: AppColors.habitColors[habit.colorSelected],
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text('reminders.title'.tr(), style: AppText.secondaryTextStyle),
                Text(
                  '$daysSummary • $formattedTime',
                  style: AppText.primaryTextStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekInfo extends StatelessWidget {
  const _WeekInfo({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(
            'habit_details.weekly_progress'.tr(),
            style: AppText.secondaryTextStyle,
          ),

          Align(
            alignment: Alignment.center,
            child: _WeekDaysCircles(
              completedDates: habit.completedDates,
              habitColor: habit.colorSelected,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakInfo extends StatelessWidget {
  const _StreakInfo({required this.currentStreak, required this.habit});

  final int currentStreak;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: double.infinity,
      height: 100,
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
                'habit_details.weekly_streak'.tr(),
                style: AppText.secondaryTextStyle,
              ),
              _StreakCounter(
                currentStreak: currentStreak,
                completedDates: habit.completedDates,
              ),
            ],
          ),

          Column(
            spacing: 5,
            children: [
              Text(
                'habit_details.goal'.tr(),
                style: AppText.secondaryTextStyle,
              ),
              Text(
                'habit.days_per_week'.plural(habit.goalPerWeek),
                style: AppText.primaryTextStyle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitInfo extends StatelessWidget {
  const _HabitInfo({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        UtilityWidgets.mediumVSeparator,
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.habitColors[habit.colorSelected],
            borderRadius: BorderRadius.circular(AppStyles.radius * 2),
          ),
          child: Icon(
            HabitIcons.icons[habit.iconSelected],
            color: Colors.white,
            size: 50,
          ),
        ),
        UtilityWidgets.littleVSeparator,
        Text(
          habit.name,
          style: AppText.titleTextStyle,
          textAlign: TextAlign.center,
        ),
        Text(
          habit.description,
          style: AppText.secondaryTextStyle,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StreakCounter extends StatefulWidget {
  final List<DateTime> completedDates;
  final int currentStreak;
  const _StreakCounter({
    required this.currentStreak,
    required this.completedDates,
  });

  @override
  State<_StreakCounter> createState() => _StreakCounterState();
}

class _StreakCounterState extends State<_StreakCounter>
    with TickerProviderStateMixin {
  late final AnimationController _shimmerController;
  late final AnimationController _scaleController;
  late int previousStreak;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: Durations.long1,
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: Durations.short1,
    );

    previousStreak = widget.currentStreak;
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int currentStreak = widget.currentStreak;

    if (currentStreak > previousStreak) {
      _shimmerController.forward(from: 0);
      _scaleController.forward(from: 0);
    }
    previousStreak = currentStreak;

    bool activeStreak = currentStreak > 0;

    final weeksText = Text(
      'habit_details.weeks_count'.plural(currentStreak),
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.textTertiary,
      ),
    );

    const fireIcon = Icon(
      Icons.local_fire_department,
      size: AppStyles.iconsSize,
      color: AppColors.textTertiary,
    );

    return Row(
          children: [
            activeStreak ? GoldenAnimatedGradient(child: fireIcon) : fireIcon,
            activeStreak
                ? GradientAnimationText(
                    text: weeksText,
                    colors: AppColors.goldenGradient,
                    duration: const Duration(seconds: 3),
                    transform: const GradientRotation(math.pi / 4),
                    key: ValueKey(currentStreak),
                  )
                : weeksText,
          ],
        )
        .animate(
          controller: _shimmerController,
          autoPlay: false,
          effects: [
            const ShimmerEffect(color: Colors.white, duration: Durations.long1),
          ],
        )
        .animate(
          autoPlay: false,
          controller: _scaleController,
          effects: [
            AppAnimations.bounceEffect(beginScale: activeStreak ? 1.1 : 1.0),
          ],
          onComplete: (controller) => {controller.reverse()},
        );
  }
}

class _WeekDaysCircles extends StatelessWidget {
  final List<DateTime> completedDates;
  final int habitColor;
  const _WeekDaysCircles({
    required this.completedDates,
    required this.habitColor,
  });

  List<DateTime> thisWeek() {
    final today = DateTime.now();

    final monday = today.subtract(Duration(days: today.weekday - 1));

    List<DateTime> week = List.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    return week;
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

    final weekLetters = [
      'weekdays.initial.mon'.tr(),
      'weekdays.initial.tue'.tr(),
      'weekdays.initial.wed'.tr(),
      'weekdays.initial.thu'.tr(),
      'weekdays.initial.fri'.tr(),
      'weekdays.initial.sat'.tr(),
      'weekdays.initial.sun'.tr(),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,

      children: List.generate(7, (i) {
        final state = circles[i];

        return Column(
          children: [
            Text(weekLetters[i], style: AppText.tertiaryTextStyle),

            _CheckIcon(state: state, index: i, habitcolor: habitColor),
          ],
        );
      }),
    );
  }
}

class _CheckIcon extends StatefulWidget {
  final int state, index, habitcolor;
  const _CheckIcon({
    required this.state,
    required this.index,
    required this.habitcolor,
  });

  @override
  State<_CheckIcon> createState() => _CheckIconState();
}

class _CheckIconState extends State<_CheckIcon> with TickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: Durations.long1,
    );

    if (widget.state == 1) {
      _shimmerController.forward(from: 0);
    }
  }

  Color? circleColor(int val) {
    switch (val) {
      case 0:
        return AppColors.background;
      case 1:
        return AppColors.habitColors[widget.habitcolor];
      case 2:
        return AppColors.borders;
    }
    return null;
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.state == 1;

    if (isActive && DateTime.now().weekday - 1 == widget.index) {
      _shimmerController.forward(from: 0);
    }

    return AnimatedScale(
      scale: isActive ? 1.1 : 1,
      duration: Durations.medium1,
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        width: AppStyles.iconsSize,
        height: AppStyles.iconsSize,
        duration: AppStyles.quickAnimationsDuration,
        curve: Curves.ease,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: circleColor(widget.state),
        ),
        alignment: AlignmentGeometry.center,
        child: isActive
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : null,
      ),
    ).animate(
      autoPlay: false,
      controller: _shimmerController,
      effects: [const ShimmerEffect(color: Colors.white)],
    );
  }
}
