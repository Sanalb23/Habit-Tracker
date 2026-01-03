import 'package:features_tour/features_tour.dart';
import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/new_habit_screen.dart';
import 'package:new_habit_tracker/widgets/habit_item.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:provider/provider.dart';

class NameText extends StatelessWidget {
  const NameText({super.key});

  @override
  Widget build(BuildContext context) {
    final String? userName = context.watch<UserProvider>().userName;

    return Text.rich(
      style: AppText.titleTextStyle,
      TextSpan(
        text: "Hello",
        children: [
          userName != null
              ? TextSpan(text: ", $userName!")
              : TextSpan(text: " again!"),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            NameText(),
            UtilityWidgets.littleHSeparator,
            Icon(Icons.waving_hand_rounded, color: AppColors.textSecondary),
          ],
        ),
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

class ItemsListView extends StatelessWidget {
  const ItemsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<HabitEntry> habitEntries = context
        .watch<HabitsListProvider>()
        .habits;

    final launchStage = Provider.of<UserProvider>(context).launchStage();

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
              return Divider(
                thickness: 0.8,
                radius: BorderRadius.circular(12),
                indent: 20,
                endIndent: 20,
                color: AppColors.borders,
              );
            },
            itemBuilder: (BuildContext context, int index) {
              return launchStage < 2 && habitEntries.length == 1
                  ? _HabitItemTour(habitEntry: habitEntries[index])
                  : HabitItem(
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _tourController.start(
          context,
          firstIndexTimeout: Duration.zero,
          preDialogConfig: PreDialogConfig(enabled: false),
          onState: (state) {
            switch (state) {
              case TourCompleted _:
                Provider.of<UserProvider>(
                  context,
                  listen: false,
                ).setLaunchStage(2);
                break;
              default:
            }
          },
        );
      }
    });

    super.initState();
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
          habitEntry: widget.habitEntry,
          checkButtonWrapper: (child) => FeaturesTour(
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
