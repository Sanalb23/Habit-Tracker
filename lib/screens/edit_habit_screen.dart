import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/page_transitions.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/screens/home_screen.dart';
import 'package:new_habit_tracker/widgets/habit_form.dart';
import 'package:provider/provider.dart';

class EditHabitScreen extends StatelessWidget {
  final HabitEntry habitEntry;
  const EditHabitScreen({super.key, required this.habitEntry});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final habit = HabitModel()
      ..name = habitEntry.habit.name
      ..description = habitEntry.habit.description
      ..colorSelected = habitEntry.habit.colorSelected
      ..iconSelected = habitEntry.habit.iconSelected
      ..goalPerWeek = habitEntry.habit.goalPerWeek
      ..completedDates = habitEntry.habit.completedDates;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit habit", style: AppText.titleTextStyle),
      ),
      body: Padding(
        padding: AppStyles.paddingAll,
        child: SizedBox.expand(
          child: HabitFormScreen(habit: habit, formKey: formKey),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            context.read<HabitsListProvider>().editHabit(habitEntry.key, habit);
            Navigator.pop(context);

            /*Navigator.pushAndRemoveUntil(
              context,
              PageTransitions.sizePageTransition(const HomeScreen()),
              (v) => false,
            );*/
          }
        },
        child: const Icon(Icons.save, color: Colors.white),
      ),
    );
  }
}
