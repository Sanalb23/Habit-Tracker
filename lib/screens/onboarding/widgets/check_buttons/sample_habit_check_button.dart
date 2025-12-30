import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';

class SampleHabitCheckButton extends StatelessWidget {
  const SampleHabitCheckButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.background,
      ),
    );
  }
}
