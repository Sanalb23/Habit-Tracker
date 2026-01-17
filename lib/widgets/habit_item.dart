import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:new_habit_tracker/common/page_transitions.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/habit_icons.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/common/styles/widgets/animated_gradients.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/edit_habit_screen.dart';
import 'package:new_habit_tracker/screens/habit_details_screen.dart';
import 'package:provider/provider.dart';

class HabitItem extends StatefulWidget {
  final dynamic habitkey;
  final Widget Function(Widget child)? checkButtonTourWrapper;
  const HabitItem({
    super.key,
    required this.habitkey,
    this.checkButtonTourWrapper,
  });

  @override
  State<HabitItem> createState() => _HabitItemState();
}

class _HabitItemState extends State<HabitItem> {
  @override
  Widget build(BuildContext context) {
    final habit = context.read<HabitsListProvider>().getHabit(widget.habitkey);
    final completedToday = habit.isCompletedToday();

    var checkButton = _CheckButton(
      habit: habit,
      completedToday: completedToday,
      onTap: () => setState(() {
        habit.toggleCompleted();
      }),
    );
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
              _HabitProgressInfo(habit: habit),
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
                if (widget.checkButtonTourWrapper != null &&
                    context.read<UserProvider>().hasSeenTutorial() == false) {
                  return;
                }

                Navigator.push(
                  context,
                  PageTransitions.sizePageTransition(
                    HabitDetailsScreen(habitKey: widget.habitkey),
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
                        Expanded(
                          child: _EditHabitButton(
                            habitKey: widget.habitkey,
                            popBottomSheet: () => Navigator.pop(context),
                          ),
                        ),
                        Expanded(
                          child: _RemoveHabitButton(habitKey: widget.habitkey),
                        ),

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
                  child: widget.checkButtonTourWrapper != null
                      ? widget.checkButtonTourWrapper!(checkButton)
                      : checkButton,
                ),
              ),
            ),
          ),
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

class _HabitProgressInfo extends StatefulWidget {
  const _HabitProgressInfo({required this.habit});

  final HabitModel habit;

  @override
  State<_HabitProgressInfo> createState() => _HabitProgressInfoState();
}

class _HabitProgressInfoState extends State<_HabitProgressInfo> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(widget.habit.name, style: AppText.primaryTextStyle),
        Row(
          spacing: 4,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _WeekProgressCounter(habit: widget.habit),
            _StreakCounter(habit: widget.habit),
          ],
        ),
      ],
    );
  }
}

class _WeekProgressCounter extends StatefulWidget {
  final HabitModel habit;
  const _WeekProgressCounter({required this.habit});

  @override
  State<_WeekProgressCounter> createState() => _WeekProgressCounterState();
}

class _WeekProgressCounterState extends State<_WeekProgressCounter> {
  @override
  Widget build(BuildContext context) {
    int thisWeekProgress = widget.habit.getThisWeekProgress();

    return Container(
      height: 25,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        color: AppColors.background,
      ),
      child: Center(
        child: Text(
          "$thisWeekProgress/${widget.habit.goalPerWeek}",
          style: TextStyle(
            color: thisWeekProgress >= widget.habit.goalPerWeek
                ? AppColors.habitColors[widget.habit.colorSelected]
                : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

class _StreakCounter extends StatelessWidget {
  const _StreakCounter({required this.habit});

  final HabitModel habit;

  @override
  Widget build(BuildContext context) {
    int currentStreak = habit.getCurrentStreak();
    var row = Row(
      spacing: 4,
      children: [
        Icon(
          Icons.local_fire_department_outlined,
          color: Colors.blueGrey,
          size: 15,
        ),
        Text(
          currentStreak.toString(),
          style: TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    );
    return Container(
      height: 25,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        color: AppColors.background,
      ),
      child: Center(
        child: currentStreak > 0 ? GoldenAnimatedGradient(child: row) : row,
      ),
    );
  }
}

class _CheckButton extends StatefulWidget {
  const _CheckButton({
    required this.completedToday,
    required this.habit,
    this.onTap,
  });

  final bool completedToday;
  final HabitModel habit;
  final Function()? onTap;

  @override
  State<_CheckButton> createState() => _CheckButtonState();
}

class _CheckButtonState extends State<_CheckButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onTap?.call();

        if (!widget.completedToday) _controller.forward(from: 0);
      },
      child: AnimatedScale(
        curve: Curves.easeOutBack,
        scale: widget.completedToday ? 1.1 : 1,
        duration: AppStyles.mediumAnimationsDuration,
        child:
            AnimatedContainer(
              width: 50,
              height: 50,
              duration: Duration(),

              curve: Curves.easeIn,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: BoxBorder.all(
                  color: AppColors.borders,
                  width: AppStyles.thinBordersWidth,
                ),
                color: widget.completedToday
                    ? AppColors.habitColors[widget.habit.colorSelected]
                    : AppColors.background,
              ),
              child: widget.completedToday
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: Offset(2.0, 2.0),
                          blurRadius: 3.0,
                          color: Colors.black.withAlpha(127),
                        ),
                      ],
                    )
                  : null,
            ).animate(
              autoPlay: false,
              controller: _controller,
              effects: [const ShimmerEffect(color: Colors.white)],
            ),
      ),
    );
  }
}

class _RemoveHabitButton extends StatelessWidget {
  final dynamic habitKey;
  const _RemoveHabitButton({required this.habitKey});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text("Delete habit?"),
            titleTextStyle: AppText.titleTextStyle,
            content: const Text("This will remove the habit and its progress."),
            contentTextStyle: AppText.secondaryTextStyle,

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("No", style: AppText.tertiaryTextStyle),
              ),
              TextButton(
                onPressed: () {
                  context.read<HabitsListProvider>().removeHabit(habitKey);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("Yes", style: AppText.tertiaryTextStyle),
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

class _EditHabitButton extends StatelessWidget {
  final Function popBottomSheet;
  final dynamic habitKey;
  const _EditHabitButton({
    required this.habitKey,
    required this.popBottomSheet,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          PageTransitions.sizePageTransition(
            EditHabitScreen(habitKey: habitKey, popBottomSheet: popBottomSheet),
          ),
        );
        /*
        Navigator.of(context).push(
          PageTransition(
            child: EditHabitScreen(habitEntry: habitEntry),
            type: PageTransitionType.blur,
            duration: AppStyles.quickAnimationsDuration,
          ),
        );*/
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
