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
    return  Scaffold(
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
              return HabitItem(
                habitEntry: habitEntries[index],
                key: UniqueKey(),
              );
            },
          );
  }
}
