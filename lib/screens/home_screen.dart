import 'dart:math' as math;
import 'package:features_tour/features_tour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gradient_animation_text/flutter_gradient_animation_text.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/new_habit_screen.dart';
import 'package:new_habit_tracker/widgets/habit_item.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            _NameText(),
            UtilityWidgets.littleHSeparator,
            Icon(Icons.waving_hand_rounded, color: AppColors.textSecondary),
          ],
        ),
        actions: [const _AppBarSettings()],
      ),
      body: SafeArea(
        child: Container(
          padding: AppStyles.paddingAll,
          child: const ItemsListView(),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewHabitScreen()),
          );
        },
      ),
    );
  }
}

class _NameText extends StatelessWidget {
  const _NameText();

  @override
  Widget build(BuildContext context) {
    final String? userName = context.watch<UserProvider>().userName;

    return Row(
      children: [
        const Text("Hello", style: AppText.titleTextStyle),

        if (userName != null && userName.isNotEmpty) ...[
          const Text(", ", style: AppText.titleTextStyle),
          GradientAnimationText(
            key: Key(userName),
            text: Text(userName, style: AppText.titleTextStyle),
            colors: [
              AppColors.textPrimary,
              const Color.fromARGB(255, 163, 218, 243),
              const Color.fromARGB(255, 147, 192, 214),
            ],
            duration: const Duration(seconds: 10),
            transform: const GradientRotation(math.pi / 4),
          ),
        ],
      ],
    );
  }
}

class _AppBarSettings extends StatelessWidget {
  const _AppBarSettings();

  void showNameInputDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radius),
        ),

        backgroundColor: AppColors.background,
        title: const Text("Enter your name", style: AppText.titleTextStyle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel", style: AppText.secondaryTextStyle),
          ),
        ],
        content: TextField(
          style: AppText.primaryTextStyle,
          autofocus: true,
          onSubmitted: (value) {
            context.read<UserProvider>().updateName(value);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      onSelected: (value) {
        switch (value) {
          case 'change_name':
            showNameInputDialog(context);
            break;
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        const PopupMenuItem(
          value: 'change_name',
          child: Row(
            spacing: AppStyles.padding,
            children: [
              Icon(Icons.edit, color: AppColors.textSecondary),
              Text(
                "Change Name",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'reset_habits',
          child: Row(
            spacing: AppStyles.padding,
            children: [
              Icon(
                Icons.settings_backup_restore_rounded,
                color: AppColors.textSecondary,
              ),
              Text(
                "Reset Habits",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
      icon: const Icon(Icons.settings),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        side: BorderSide(width: 1, color: AppColors.borders),
      ),
    );
  }
}

class ItemsListView extends StatelessWidget {
  const ItemsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<HabitEntry> habitEntries = context
        .watch<HabitsListProvider>()
        .habits;

    final launchStage = context.read<UserProvider>().launchStage();

    return habitEntries.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "You don't have any habits yet",
                  style: AppText.secondaryTextStyle,
                ),
                Text(
                  "Create your first one when you're ready",
                  style: AppText.tertiaryTextStyle,
                ),
              ],
            ),
          )
        : ListView.separated(
            itemCount: habitEntries.length,
            separatorBuilder: (BuildContext context, int index) {
              return const Divider(
                height: AppStyles.padding / 2,
                color: Colors.transparent,
              );
            },
            itemBuilder: (BuildContext context, int index) {
              return launchStage < 2 && habitEntries.length == 1
                  ? _HabitItemTour(habitEntry: habitEntries[index])
                  : HabitItem(
                      habitsProvider: context.read<HabitsListProvider>(),
                      habitEntry: habitEntries[index],
                      key: UniqueKey(),
                    );
            },
          );
  }
}

class _HabitItemTour extends StatefulWidget {
  const _HabitItemTour({required this.habitEntry});

  final HabitEntry habitEntry;

  @override
  State<_HabitItemTour> createState() => _HabitItemTourState();
}

class _HabitItemTourState extends State<_HabitItemTour> {
  final _tourController = FeaturesTourController('HabitTour');

  final _childConfig = ChildConfig(
    zoomScale: 1.01,
    animationDuration: Durations.long4,
    backgroundColor: AppColors.borders,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final userProvider = context.read<UserProvider>();

      _tourController.start(
        context,
        preDialogConfig: PreDialogConfig(enabled: false),
        onState: (state) {
          switch (state) {
            case TourCompleted _:
              userProvider.setLaunchStage(2);
              break;
            default:
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FeaturesTour(
      controller: _tourController,
      index: 0,
      childConfig: _childConfig,
      introduce: const Text(
        'Tap the habit to view its details.',
        style: AppText.primaryTextStyle,
      ),
      child: FeaturesTour(
        controller: _tourController,
        index: 1,
        childConfig: _childConfig,
        introduce: const Text(
          'Long press to edit or delete it.',
          style: AppText.primaryTextStyle,
        ),
        child: HabitItem(
          habitsProvider: context.read<HabitsListProvider>(),
          habitEntry: widget.habitEntry,
          checkButtonTourWrapper: (child) => FeaturesTour(
            controller: _tourController,
            index: 2,
            childConfig: ChildConfig(
              shapeBorder: CircleBorder(),
              backgroundColor: AppColors.borders,
              zoomScale: 1.06,
              animationDuration: Durations.long4,
            ),
            introduce: const Text(
              'Each day you complete a habit, tap the checkmark.',
              style: AppText.primaryTextStyle,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
