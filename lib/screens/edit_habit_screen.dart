import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';
import 'package:new_habit_tracker/providers/habits_list_provider.dart';
import 'package:new_habit_tracker/widgets/habit_form.dart';
import 'package:provider/provider.dart';

class EditHabitScreen extends StatelessWidget {
  final dynamic habitKey;
  final Function? popBottomSheet;
  const EditHabitScreen({
    super.key,
    required this.habitKey,
    this.popBottomSheet,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final originalHabit = context.read<HabitsListProvider>().getHabit(habitKey);
    final habit = HabitModel()
      ..name = originalHabit.name
      ..description = originalHabit.description
      ..colorSelected = originalHabit.colorSelected
      ..iconSelected = originalHabit.iconSelected
      ..goalPerWeek = originalHabit.goalPerWeek
      ..completedDates = originalHabit.completedDates;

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
            context.read<HabitsListProvider>().editHabit(habitKey, habit);

            if (popBottomSheet != null) {
              popBottomSheet!.call();
            }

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
