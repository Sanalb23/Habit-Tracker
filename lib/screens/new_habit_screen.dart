import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/widgets/habit_form.dart';
import 'package:provider/provider.dart';

class NewHabitScreen extends StatefulWidget {
  const NewHabitScreen({super.key});

  @override
  State<NewHabitScreen> createState() => _NewHabitScreenState();
}

class _NewHabitScreenState extends State<NewHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  Habit _habit = Habit();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Habit", style: AppText.titleTextStyle),
      ),
      body: Padding(
        padding: AppStyles.paddingAll,
        child: SizedBox.expand(
          child: HabitFormScreen(
            habit: _habit,
            formKey: _formKey,
            onChanged: (updatedHabit) => setState(() => _habit = updatedHabit),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            context.read<HabitsListProvider>().addHabit(_habit);
            Navigator.pop(context);
          }
        },
        child: const Icon(Icons.check, color: Colors.white),
      ),
    );
  }
}
