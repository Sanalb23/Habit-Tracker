import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/page_transitions.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/screens/home_screen.dart';
import 'package:new_habit_tracker/widgets/habit_form.dart';
import 'package:provider/provider.dart';

class NewHabitScreen extends StatelessWidget {
  const NewHabitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final habit = HabitModel();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Habit", style: AppText.titleTextStyle),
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
            context.read<HabitsListProvider>().addHabit(habit);
            Navigator.pop(context);

            /*Navigator.pushAndRemoveUntil(
              context,
              PageTransitions.sizePageTransition(const HomeScreen()),
              (v) => false,
            );*/
          }
        },
        child: const Icon(Icons.check, color: Colors.white),
      ),
    );
  }
}
