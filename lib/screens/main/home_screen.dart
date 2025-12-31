// ignore_for_file: deprecated_member_use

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
import 'package:showcaseview/showcaseview.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      ),
      body: SafeArea(
        child: Container(
          padding: AppStyles.paddingAll,
          child: ShowCaseWidget(
            builder: (context) => _ItemsListView(
              isFirstLaunch: context.watch<UserProvider>().isFirstLaunch(),
            ),
          ),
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

class _ItemsListView extends StatefulWidget {
  final bool isFirstLaunch;
  const _ItemsListView({required this.isFirstLaunch});

  @override
  State<_ItemsListView> createState() => _ItemsListViewState();
}

class _ItemsListViewState extends State<_ItemsListView> {
  @override
  Widget build(BuildContext context) {
    final List<HabitEntry> habitEntries = context
        .watch<HabitsListProvider>()
        .habits;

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
              return widget.isFirstLaunch && habitEntries.isNotEmpty
                  ? _HabitItemShowcase(habitEntries: habitEntries, index: index)
                  : HabitItem(
                      habitEntry: habitEntries[index],
                      key: UniqueKey(),
                    );
            },
          );
  }
}

class _NameText extends StatelessWidget {
  const _NameText();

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

class _HabitItemShowcase extends StatefulWidget {
  final List<HabitEntry> habitEntries;
  final int index;

  const _HabitItemShowcase({required this.habitEntries, required this.index});

  @override
  State<_HabitItemShowcase> createState() => _HabitItemShowcaseState();
}

class _HabitItemShowcaseState extends State<_HabitItemShowcase> {
  final _habitShowcasekey = GlobalKey();

  int _currentShowcaseStep = 0;

  final _showcaseDescription = [
    "Tap a habit to view its progress,Long press to edit or delete a habit",
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowCaseWidget.of(context).startShowCase([_habitShowcasekey]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Showcase(
      key: _habitShowcasekey,
      description: _showcaseDescription[_currentShowcaseStep],
      overlayColor: AppColors.background,
      child: HabitItem(
        habitEntry: widget.habitEntries[widget.index],
        key: UniqueKey(),
      ),
    );
  }
}
