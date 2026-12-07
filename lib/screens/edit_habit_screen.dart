import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/widgets/habit_form.dart';
import 'package:provider/provider.dart';

class EditHabitScreen extends StatefulWidget {
  final dynamic habitKey;
  final Function? popBottomSheet;

  const EditHabitScreen({
    super.key,
    required this.habitKey,
    this.popBottomSheet,
  });

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late Habit _habit;

  @override
  void initState() {
    super.initState();
    _habit = context.read<HabitsListProvider>().getHabit(widget.habitKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit habit", style: AppText.titleTextStyle),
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
            context.read<HabitsListProvider>().editHabit(
              widget.habitKey,
              _habit,
            );

            if (widget.popBottomSheet != null) {
              widget.popBottomSheet!.call();
            }

            Navigator.pop(context);
          }
        },
        child: const Icon(Icons.save, color: Colors.white),
      ),
    );
  }
}
