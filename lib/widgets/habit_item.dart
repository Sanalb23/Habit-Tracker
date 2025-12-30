import 'package:bouncing_widget/bouncing_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/habit_icons.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/screens/edit_habit_screen.dart';
import 'package:new_habit_tracker/screens/habit_details_screen.dart';
import 'package:provider/provider.dart';

class HabitItem extends StatefulWidget {
  final HabitEntry habitEntry;
  const HabitItem({super.key, required this.habitEntry});

  @override
  State<HabitItem> createState() => _HabitItemState();
}

class _HabitItemState extends State<HabitItem> {

  @override
  Widget build(BuildContext context) {
    final habit = widget.habitEntry.habit;
    final completedToday = habit.isCompletedToday();

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppStyles.radius),
            border: BoxBorder.all(
              width: AppStyles.thinBordersWidth,
              color: AppColors.borders,
            ),
          ),
          padding: AppStyles.paddingAll,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              _HabitIcon(habit: habit),
              UtilityWidgets.littleHSeparator,
              _HabitInfo(habit: habit),
            ],
          ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              highlightColor: Colors.white10,
              splashColor: Colors.white12,
              borderRadius: BorderRadius.circular(AppStyles.radius),
              onTap: () {
                Navigator.of(context).push(
                  PageTransition(
                    child: HabitDetailsScreen(habitEntry: widget.habitEntry),
                    type: PageTransitionType.blur,
                    duration: Durations.short2,
                    reverseDuration: Durations.short2,
                    curve: Curves.ease,
                  ),
                );
              },
              onLongPress: () {
                showModalBottomSheet(
                  showDragHandle: true,
                  backgroundColor: AppColors.surface,

                  context: context,
                  builder: (BuildContext context) => Container(
                    padding: EdgeInsets.all(AppStyles.padding + 10),
                    height: 225,
                    width: double.infinity,
                    child: Column(
                      spacing: 10,

                      children: [
                        Expanded(child: EditHabitButton(widget: widget)),
                        Expanded(child: RemoveHabitButton(widget: widget)),

                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            "Cancel",
                            style: AppText.tertiaryTextStyle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: Align(
                alignment: AlignmentGeometry.centerRight,
                child: Padding(
                  padding: AppStyles.paddingAll,
                  child: BouncingWidget(
                    duration: Durations.short2,
                    onPressed: () => setState(() {
                      habit.toggleCompleted();
                    }),
                    child: AnimatedContainer(
                      width: 50,
                      height: 50,
                      duration: Durations.short2,

                      curve: Curves.easeIn,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: BoxBorder.all(
                          color: AppColors.borders,
                          width: AppStyles.thinBordersWidth,
                        ),
                        color: completedToday
                            ? AppColors.habitColors[habit.colorSelected]
                            : AppColors.background,
                      ),
                      child: completedToday
                          ? Icon(
                              Icons.check,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  offset: Offset(2.0, 2.0),
                                  blurRadius: 3.0,
                                  color: Colors.black.withAlpha(127),
                                ),
                              ], // Color con transparencia],
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class RemoveHabitButton extends StatelessWidget {
  const RemoveHabitButton({super.key, required this.widget});

  final HabitItem widget;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text("Delete habit?"),
            titleTextStyle: AppText.primaryTextStyle,
            content: Text("This will remove the habit and its progress."),
            contentTextStyle: AppText.secondaryTextStyle,

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("No", style: AppText.tertiaryTextStyle),
              ),
              TextButton(
                onPressed: () {
                  context.read<HabitsListProvider>().removeHabit(
                    widget.habitEntry.key,
                  );
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text("Yes", style: AppText.tertiaryTextStyle),
              ),
            ],
          ),
        );
      },
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.borders),
      child: Row(
        spacing: AppStyles.padding,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(
            Icons.delete,
            size: AppStyles.iconsSize - 5,
            color: AppColors.habitColors[2],
          ),
          Text(
            "Delete habit",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class EditHabitButton extends StatelessWidget {
  const EditHabitButton({super.key, required this.widget});

  final HabitItem widget;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.of(context).push(
          PageTransition(
            child: EditHabitScreen(habitEntry: widget.habitEntry),
            type: PageTransitionType.blur,
            duration: Durations.short3,
          ),
        );
      },
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.borders),
      child: Row(
        spacing: AppStyles.padding,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(
            Icons.edit,
            size: AppStyles.iconsSize - 5,
            color: AppColors.habitColors[0],
          ),
          const Text(
            "Edit habit",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _HabitInfo extends StatelessWidget {
  const _HabitInfo({required this.habit});

  final HabitModel habit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(habit.name, style: AppText.primaryTextStyle),
        Row(
          spacing: 4,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            WeekProgressCounter(
              weekProgress: habit.getThisWeekProgress(),
              goalPerWeek: habit.goalPerWeek,
              color: habit.colorSelected,
            ),
            Container(
              height: 25,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppStyles.radius),
                color: AppColors.background,
              ),
              child: Center(
                child: Row(
                  spacing: 4,
                  children: [
                    Icon(
                      Icons.local_fire_department_outlined,
                      color: habit.getCurrentStreak() > 0
                          ? Colors.orangeAccent
                          : Colors.blueGrey,
                      size: 15,
                    ),
                    Text(
                      habit.getCurrentStreak().toString(),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HabitIcon extends StatelessWidget {
  const _HabitIcon({required this.habit});

  final HabitModel habit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppStyles.paddingAll,
      decoration: BoxDecoration(
        color: AppColors.habitColors[habit.colorSelected],
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      child: Icon(HabitIcons.icons[habit.iconSelected], color: Colors.white),
    );
  }
}

class WeekProgressCounter extends StatefulWidget {
  final int weekProgress;
  final int goalPerWeek;
  final int color;
  const WeekProgressCounter({
    super.key,
    required this.weekProgress,
    required this.goalPerWeek,
    required this.color,
  });

  @override
  State<WeekProgressCounter> createState() => _WeekProgressCounterState();
}

class _WeekProgressCounterState extends State<WeekProgressCounter> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 25,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        color: AppColors.background,
      ),
      child: Center(
        child: Text(
          "${widget.weekProgress}/${widget.goalPerWeek}",
          style: TextStyle(
            color: widget.weekProgress >= widget.goalPerWeek
                ? AppColors.habitColors[widget.color]
                : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
